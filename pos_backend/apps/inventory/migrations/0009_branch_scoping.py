"""Aislamiento por sucursal para categorías, productos y configuración de inventario."""

import os

import django.db.models.deletion
from django.db import migrations, models


def _pick_main_branch(Branch) -> str | None:
    preferred = os.environ.get("DEFAULT_MAIN_BRANCH", "").strip().upper()
    if preferred and Branch.objects.filter(code=preferred).exists():
        return preferred
    # Usar la sucursal más antigua (con o sin `active=True`): suele ser la que
    # posee el histórico real cuando una segunda tienda nueva ya está activa.
    oldest = Branch.objects.order_by("created_at", "code").first()
    return None if oldest is None else oldest.code


def backfill_inventory_branches(apps, schema_editor) -> None:
    Branch = apps.get_model("branches", "Branch")
    Category = apps.get_model("inventory", "Category")
    Subcategory = apps.get_model("inventory", "Subcategory")
    Product = apps.get_model("inventory", "Product")
    BranchInventory = apps.get_model("inventory", "BranchInventory")
    InventoryMovement = apps.get_model("inventory", "InventoryMovement")
    InventorySettings = apps.get_model("inventory", "InventorySettings")
    PurchaseInvoiceItem = apps.get_model("inventory", "PurchaseInvoiceItem")
    SaleDetail = apps.get_model("sales", "SaleDetail")

    branch_codes = list(
        Branch.objects.order_by("created_at", "code").values_list("code", flat=True)
    )
    main_code = _pick_main_branch(Branch)
    if main_code is None:
        return

    # Asignar todo lo existente a la tienda principal.
    Category.objects.filter(branch__isnull=True).update(branch_id=main_code)
    Product.objects.filter(branch__isnull=True).update(branch_id=main_code)

    # Configuración de inventario: una fila por sucursal, copiando la actual.
    existing_settings = list(InventorySettings.objects.order_by("id"))
    default_mode = existing_settings[0].minimum_stock_mode if existing_settings else "MANUAL"
    if existing_settings:
        primary_settings = existing_settings[0]
        primary_settings.branch_id = main_code
        primary_settings.save(update_fields=["branch"])
        for extra in existing_settings[1:]:
            extra.delete()
    else:
        InventorySettings.objects.create(branch_id=main_code, minimum_stock_mode=default_mode)
    for code in branch_codes:
        if code != main_code:
            InventorySettings.objects.get_or_create(
                branch_id=code, defaults={"minimum_stock_mode": default_mode}
            )

    # Si otra sucursal ya tenía ventas, compras, movimientos o stock positivo
    # sobre productos existentes, clonar solo esos productos/categorías hacia
    # esa sucursal para no romper las claves foráneas históricas ni mezclar sedes.
    referenced_pairs: set[tuple[str, int]] = set()
    for b_code, p_id in (
        SaleDetail.objects.exclude(sale__branch_id=main_code)
        .values_list("sale__branch_id", "product_id")
        .distinct()
    ):
        referenced_pairs.add((b_code, p_id))
    for b_code, p_id in (
        PurchaseInvoiceItem.objects.exclude(invoice__branch_id=main_code)
        .values_list("invoice__branch_id", "product_id")
        .distinct()
    ):
        referenced_pairs.add((b_code, p_id))
    for b_code, p_id in (
        InventoryMovement.objects.exclude(branch_id=main_code)
        .values_list("branch_id", "product_id")
        .distinct()
    ):
        referenced_pairs.add((b_code, p_id))
    for b_code, p_id in (
        BranchInventory.objects.exclude(branch_id=main_code)
        .filter(current_stock__gt=0)
        .values_list("branch_id", "product_id")
        .distinct()
    ):
        referenced_pairs.add((b_code, p_id))

    category_map: dict[tuple[str, int], int] = {}
    subcategory_map: dict[tuple[str, int], int] = {}

    for b_code, p_id in sorted(referenced_pairs):
        orig_product = Product.objects.select_related("category", "subcategory").get(pk=p_id)
        cat_key = (b_code, orig_product.category_id)
        if cat_key not in category_map:
            cloned_cat = Category.objects.create(
                branch_id=b_code,
                name=orig_product.category.name,
                icon=orig_product.category.icon,
                active=orig_product.category.active,
            )
            category_map[cat_key] = cloned_cat.pk
        new_cat_id = category_map[cat_key]

        new_sub_id = None
        if orig_product.subcategory_id is not None:
            sub_key = (b_code, orig_product.subcategory_id)
            if sub_key not in subcategory_map:
                cloned_sub = Subcategory.objects.create(
                    category_id=new_cat_id,
                    name=orig_product.subcategory.name,
                    active=orig_product.subcategory.active,
                )
                subcategory_map[sub_key] = cloned_sub.pk
            new_sub_id = subcategory_map[sub_key]

        cloned_product = Product.objects.create(
            branch_id=b_code,
            name=orig_product.name,
            category_id=new_cat_id,
            subcategory_id=new_sub_id,
            unit_of_measure=orig_product.unit_of_measure,
            cost_price_usd=orig_product.cost_price_usd,
            sale_price_usd=orig_product.sale_price_usd,
            active=orig_product.active,
        )

        BranchInventory.objects.filter(branch_id=b_code, product_id=p_id).update(
            product_id=cloned_product.pk
        )
        InventoryMovement.objects.filter(branch_id=b_code, product_id=p_id).update(
            product_id=cloned_product.pk
        )
        PurchaseInvoiceItem.objects.filter(invoice__branch_id=b_code, product_id=p_id).update(
            product_id=cloned_product.pk
        )
        SaleDetail.objects.filter(sale__branch_id=b_code, product_id=p_id).update(
            product_id=cloned_product.pk
        )

    # Eliminar filas vacías (stock 0 y sin actividad) creadas previamente en
    # tiendas secundarias para productos que quedaron en la tienda principal.
    for inv in BranchInventory.objects.exclude(branch_id=models.F("product__branch_id")):
        if inv.current_stock == 0:
            inv.delete()


class Migration(migrations.Migration):
    dependencies = [
        ("branches", "0002_branches_from_existing_data"),
        ("inventory", "0008_purchaseinvoice_purchaseinvoiceitem_and_more"),
        ("sales", "0007_sale_cancelled_at_sale_cancelled_by"),
    ]

    operations = [
        migrations.AddField(
            model_name="category",
            name="branch",
            field=models.ForeignKey(
                db_column="branch",
                null=True,
                on_delete=django.db.models.deletion.PROTECT,
                related_name="categories",
                to="branches.branch",
                to_field="code",
            ),
        ),
        migrations.AlterField(
            model_name="category",
            name="name",
            field=models.CharField(max_length=100),
        ),
        migrations.AddField(
            model_name="product",
            name="branch",
            field=models.ForeignKey(
                db_column="branch",
                null=True,
                on_delete=django.db.models.deletion.PROTECT,
                related_name="products",
                to="branches.branch",
                to_field="code",
            ),
        ),
        migrations.AddField(
            model_name="inventorysettings",
            name="branch",
            field=models.OneToOneField(
                db_column="branch",
                null=True,
                on_delete=django.db.models.deletion.PROTECT,
                related_name="inventory_settings",
                to="branches.branch",
                to_field="code",
            ),
        ),
        migrations.RunPython(backfill_inventory_branches, migrations.RunPython.noop),
        migrations.AlterField(
            model_name="category",
            name="branch",
            field=models.ForeignKey(
                db_column="branch",
                on_delete=django.db.models.deletion.PROTECT,
                related_name="categories",
                to="branches.branch",
                to_field="code",
            ),
        ),
        migrations.AlterField(
            model_name="product",
            name="branch",
            field=models.ForeignKey(
                db_column="branch",
                on_delete=django.db.models.deletion.PROTECT,
                related_name="products",
                to="branches.branch",
                to_field="code",
            ),
        ),
        migrations.AlterField(
            model_name="inventorysettings",
            name="branch",
            field=models.OneToOneField(
                db_column="branch",
                on_delete=django.db.models.deletion.PROTECT,
                related_name="inventory_settings",
                to="branches.branch",
                to_field="code",
            ),
        ),
        migrations.AddConstraint(
            model_name="category",
            constraint=models.UniqueConstraint(
                fields=("branch", "name"), name="unique_category_branch_name"
            ),
        ),
    ]
