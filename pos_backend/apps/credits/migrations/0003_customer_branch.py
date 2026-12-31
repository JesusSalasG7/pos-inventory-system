"""Aislamiento por sucursal para clientes a crédito."""

import os

import django.db.models.deletion
from django.db import migrations, models
from django.db.models import Q


def _pick_main_branch(Branch) -> str | None:
    preferred = os.environ.get("DEFAULT_MAIN_BRANCH", "").strip().upper()
    if preferred and Branch.objects.filter(code=preferred).exists():
        return preferred
    oldest = Branch.objects.order_by("created_at", "code").first()
    return None if oldest is None else oldest.code


def backfill_customer_branches(apps, schema_editor) -> None:
    Branch = apps.get_model("branches", "Branch")
    Customer = apps.get_model("credits", "Customer")
    Credit = apps.get_model("credits", "Credit")
    CreditPayment = apps.get_model("credits", "CreditPayment")

    main_code = _pick_main_branch(Branch)
    if main_code is None:
        return

    Customer.objects.filter(branch__isnull=True).update(branch_id=main_code)

    # Si una sucursal secundaria ya tenía créditos o abonos sobre un cliente
    # existente, clonar ese cliente en esa sucursal para mantener integridad.
    referenced_pairs: set[tuple[str, int]] = set()
    for b_code, c_id in (
        Credit.objects.exclude(branch_id=main_code)
        .values_list("branch_id", "customer_id")
        .distinct()
    ):
        referenced_pairs.add((b_code, c_id))
    for b_code, c_id in (
        CreditPayment.objects.exclude(branch_id=main_code)
        .values_list("branch_id", "customer_id")
        .distinct()
    ):
        referenced_pairs.add((b_code, c_id))

    for b_code, c_id in sorted(referenced_pairs):
        orig = Customer.objects.get(pk=c_id)
        cloned = Customer.objects.create(
            branch_id=b_code,
            name=orig.name,
            tax_id=orig.tax_id,
            phone=orig.phone,
            credit_days=orig.credit_days,
            active=orig.active,
            created_by_id=orig.created_by_id,
        )
        Credit.objects.filter(branch_id=b_code, customer_id=c_id).update(customer_id=cloned.pk)
        CreditPayment.objects.filter(branch_id=b_code, customer_id=c_id).update(
            customer_id=cloned.pk
        )


class Migration(migrations.Migration):
    dependencies = [
        ("branches", "0002_branches_from_existing_data"),
        ("credits", "0002_credit_cancelled_at"),
    ]

    operations = [
        migrations.AddField(
            model_name="customer",
            name="branch",
            field=models.ForeignKey(
                db_column="branch",
                null=True,
                on_delete=django.db.models.deletion.PROTECT,
                related_name="customers",
                to="branches.branch",
                to_field="code",
            ),
        ),
        migrations.RemoveConstraint(
            model_name="customer",
            name="unique_customer_tax_id",
        ),
        migrations.RunPython(backfill_customer_branches, migrations.RunPython.noop),
        migrations.AlterField(
            model_name="customer",
            name="branch",
            field=models.ForeignKey(
                db_column="branch",
                on_delete=django.db.models.deletion.PROTECT,
                related_name="customers",
                to="branches.branch",
                to_field="code",
            ),
        ),
        migrations.AddConstraint(
            model_name="customer",
            constraint=models.UniqueConstraint(
                condition=~Q(tax_id=""),
                fields=("branch", "tax_id"),
                name="unique_customer_branch_tax_id",
            ),
        ),
    ]
