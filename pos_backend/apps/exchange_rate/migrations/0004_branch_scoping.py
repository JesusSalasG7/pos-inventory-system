"""Aislamiento por sucursal para tasas de cambio y configuración de precios."""

import os

import django.db.models.deletion
from django.db import migrations, models


def _pick_main_branch(Branch) -> str | None:
    preferred = os.environ.get("DEFAULT_MAIN_BRANCH", "").strip().upper()
    if preferred and Branch.objects.filter(code=preferred).exists():
        return preferred
    oldest = Branch.objects.order_by("created_at", "code").first()
    return None if oldest is None else oldest.code


def backfill_exchange_rate_branches(apps, schema_editor) -> None:
    Branch = apps.get_model("branches", "Branch")
    PricingSettings = apps.get_model("exchange_rate", "PricingSettings")
    ExchangeRate = apps.get_model("exchange_rate", "ExchangeRate")

    branch_codes = list(
        Branch.objects.order_by("created_at", "code").values_list("code", flat=True)
    )
    main_code = _pick_main_branch(Branch)
    if main_code is None:
        return

    # Configuración de precios: una fila por sucursal, copiando la actual.
    existing_settings = list(PricingSettings.objects.order_by("id"))
    default_mode = existing_settings[0].rate_mode if existing_settings else "BCV"
    default_round = existing_settings[0].round_ves_up if existing_settings else False
    if existing_settings:
        primary = existing_settings[0]
        primary.branch_id = main_code
        primary.save(update_fields=["branch"])
        for extra in existing_settings[1:]:
            extra.delete()
    else:
        PricingSettings.objects.create(
            branch_id=main_code, rate_mode=default_mode, round_ves_up=default_round
        )
    for code in branch_codes:
        if code != main_code:
            PricingSettings.objects.get_or_create(
                branch_id=code,
                defaults={"rate_mode": default_mode, "round_ves_up": default_round},
            )

    # Histórico de tasas: asignar las filas actuales a la tienda principal y
    # replicarlas para el resto de sedes existentes para que no queden sin tasa.
    original_rates = list(ExchangeRate.objects.order_by("created_at", "id"))
    ExchangeRate.objects.filter(branch__isnull=True).update(branch_id=main_code)
    for code in branch_codes:
        if code == main_code:
            continue
        for rate in original_rates:
            copied = ExchangeRate.objects.create(
                branch_id=code,
                usd_to_ves_rate=rate.usd_to_ves_rate,
                source=rate.source,
                effective_date=rate.effective_date,
                created_by_id=rate.created_by_id,
            )
            ExchangeRate.objects.filter(pk=copied.pk).update(created_at=rate.created_at)


class Migration(migrations.Migration):
    dependencies = [
        ("branches", "0002_branches_from_existing_data"),
        ("exchange_rate", "0003_pricingsettings"),
    ]

    operations = [
        migrations.AddField(
            model_name="pricingsettings",
            name="branch",
            field=models.OneToOneField(
                db_column="branch",
                null=True,
                on_delete=django.db.models.deletion.PROTECT,
                related_name="pricing_settings",
                to="branches.branch",
                to_field="code",
            ),
        ),
        migrations.AddField(
            model_name="exchangerate",
            name="branch",
            field=models.ForeignKey(
                db_column="branch",
                null=True,
                on_delete=django.db.models.deletion.PROTECT,
                related_name="exchange_rates",
                to="branches.branch",
                to_field="code",
            ),
        ),
        migrations.RemoveIndex(
            model_name="exchangerate",
            name="exchange_rate_created_idx",
        ),
        migrations.RunPython(backfill_exchange_rate_branches, migrations.RunPython.noop),
        migrations.AlterField(
            model_name="pricingsettings",
            name="branch",
            field=models.OneToOneField(
                db_column="branch",
                on_delete=django.db.models.deletion.PROTECT,
                related_name="pricing_settings",
                to="branches.branch",
                to_field="code",
            ),
        ),
        migrations.AlterField(
            model_name="exchangerate",
            name="branch",
            field=models.ForeignKey(
                db_column="branch",
                on_delete=django.db.models.deletion.PROTECT,
                related_name="exchange_rates",
                to="branches.branch",
                to_field="code",
            ),
        ),
        migrations.AddIndex(
            model_name="exchangerate",
            index=models.Index(
                fields=["branch", "-created_at", "-id"],
                name="exchange_rate_branch_idx",
            ),
        ),
    ]
