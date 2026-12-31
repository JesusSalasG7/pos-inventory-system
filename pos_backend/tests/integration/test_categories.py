import pytest
from rest_framework.test import APIClient

from apps.auth.models import User
from apps.inventory.models import Category
from apps.inventory.services import category_service
from core.exceptions import DomainError
from tests.factories import LAS_AMERICAS, VILLA_LIBERTAD, CategoryFactory, ProductFactory

pytestmark = pytest.mark.django_db

CATEGORIES_URL = "/api/v1/categories/"


def test_there_are_no_default_categories() -> None:
    assert not Category.objects.exists()


def test_create_category_trims_the_name() -> None:
    category = category_service.create_category(branch=VILLA_LIBERTAD, name="  Aromatizantes ")

    assert (category.branch_id, category.name, category.active) == (
        VILLA_LIBERTAD,
        "Aromatizantes",
        True,
    )


def test_same_category_name_allowed_in_different_branches() -> None:
    vl = category_service.create_category(branch=VILLA_LIBERTAD, name="Aromas")
    la = category_service.create_category(branch=LAS_AMERICAS, name="Aromas")

    assert vl.pk != la.pk
    assert list(category_service.list_categories(VILLA_LIBERTAD)) == [vl]
    assert list(category_service.list_categories(LAS_AMERICAS)) == [la]


@pytest.mark.parametrize(
    ("name", "code", "status_code"),
    [
        ("   ", "invalid_category_name", 422),
        ("AROMAS", "category_name_taken", 409),
    ],
)
def test_create_category_validates_the_name(name: str, code: str, status_code: int) -> None:
    CategoryFactory(branch=VILLA_LIBERTAD, name="Aromas")
    before = Category.objects.count()

    with pytest.raises(DomainError) as exc_info:
        category_service.create_category(branch=VILLA_LIBERTAD, name=name)

    assert (exc_info.value.code, exc_info.value.status_code) == (code, status_code)
    assert Category.objects.count() == before


def test_update_category() -> None:
    category = CategoryFactory(branch=VILLA_LIBERTAD, name="Aromas")
    CategoryFactory(branch=VILLA_LIBERTAD, name="Polvos")

    renamed = category_service.update_category(
        category.pk, branch=VILLA_LIBERTAD, name=" Aromatizantes "
    )
    assert renamed.name == "Aromatizantes"
    # Conservar su propio nombre no cuenta como repetido.
    assert (
        category_service.update_category(
            category.pk, branch=VILLA_LIBERTAD, name="aromatizantes"
        ).name
        == "aromatizantes"
    )
    with pytest.raises(DomainError) as exc_info:
        category_service.update_category(category.pk, branch=VILLA_LIBERTAD, name="polvos")
    assert exc_info.value.code == "category_name_taken"
    with pytest.raises(ValueError):
        category_service.update_category(category.pk, branch=VILLA_LIBERTAD, id=5)


def test_deactivated_category_keeps_its_products() -> None:
    category = CategoryFactory(branch=VILLA_LIBERTAD, name="Aromas")
    product = ProductFactory(branch=VILLA_LIBERTAD, category=category)

    category_service.update_category(category.pk, branch=VILLA_LIBERTAD, active=False)

    product.refresh_from_db()
    assert product.category_id == category.pk
    assert (
        list(
            category_service.list_categories(VILLA_LIBERTAD, only_active=True).filter(
                pk=category.pk
            )
        )
        == []
    )


def test_get_unknown_or_other_branch_category() -> None:
    other = CategoryFactory(branch=LAS_AMERICAS, name="Aromas")
    for category_id in (999_999, other.pk):
        with pytest.raises(DomainError) as exc_info:
            category_service.get_category(category_id, branch=VILLA_LIBERTAD)
        assert (exc_info.value.code, exc_info.value.status_code) == ("category_not_found", 404)


def test_manager_manages_categories_through_api(api_client: APIClient, manager: User) -> None:
    api_client.force_authenticate(manager)

    created = api_client.post(
        CATEGORIES_URL, {"branch": VILLA_LIBERTAD, "name": "Aromatizantes"}, format="json"
    )
    assert created.status_code == 201
    assert created.data == {
        "id": created.data["id"],
        "branch": VILLA_LIBERTAD,
        "name": "Aromatizantes",
        "icon": "",
        "active": True,
    }
    detail_url = f"{CATEGORIES_URL}{created.data['id']}/"

    assert (
        api_client.post(
            CATEGORIES_URL, {"branch": VILLA_LIBERTAD, "name": "aromatizantes"}, format="json"
        ).status_code
        == 409
    )
    assert (
        api_client.post(
            CATEGORIES_URL, {"branch": LAS_AMERICAS, "name": "aromatizantes"}, format="json"
        ).status_code
        == 201
    )
    patched = api_client.patch(
        detail_url,
        {"branch": VILLA_LIBERTAD, "name": "Aromas", "icon": "🌸", "active": False},
        format="json",
    )
    assert patched.data == {
        "id": created.data["id"],
        "branch": VILLA_LIBERTAD,
        "name": "Aromas",
        "icon": "🌸",
        "active": False,
    }
    assert api_client.get(detail_url, {"branch": VILLA_LIBERTAD}).data["name"] == "Aromas"
    assert api_client.get(detail_url, {"branch": LAS_AMERICAS}).status_code == 404
    assert api_client.get(CATEGORIES_URL, {"branch": VILLA_LIBERTAD}).data["count"] == 1
    assert (
        api_client.get(CATEGORIES_URL, {"branch": VILLA_LIBERTAD, "active": "true"}).data["count"]
        == 0
    )
    assert api_client.get(f"{CATEGORIES_URL}999999/", {"branch": VILLA_LIBERTAD}).status_code == 404


def test_supervisor_reads_but_cannot_write_categories(
    api_client: APIClient, supervisor: User
) -> None:
    category = CategoryFactory(branch=VILLA_LIBERTAD)
    api_client.force_authenticate(supervisor)

    assert api_client.get(CATEGORIES_URL).status_code == 200
    assert api_client.post(CATEGORIES_URL, {"name": "X"}, format="json").status_code == 403
    assert api_client.patch(f"{CATEGORIES_URL}{category.pk}/", {}, format="json").status_code == 403


def test_category_sticker_is_optional_and_can_be_cleared() -> None:
    automatic = category_service.create_category(branch=VILLA_LIBERTAD, name="Aromas")
    chosen = category_service.create_category(branch=VILLA_LIBERTAD, name="Limpieza", icon=" 🧽 ")

    assert (automatic.icon, chosen.icon) == ("", "🧽")
    assert category_service.update_category(chosen.pk, branch=VILLA_LIBERTAD, icon="").icon == ""


def test_products_carry_the_sticker_of_their_category(api_client: APIClient, manager: User) -> None:
    product = ProductFactory(
        branch=VILLA_LIBERTAD,
        category=CategoryFactory(branch=VILLA_LIBERTAD, name="Limpieza", icon="🧽"),
    )
    api_client.force_authenticate(manager)

    data = api_client.get(f"/api/v1/products/{product.pk}/", {"branch": VILLA_LIBERTAD}).data

    assert (data["category_name"], data["category_icon"]) == ("Limpieza", "🧽")
