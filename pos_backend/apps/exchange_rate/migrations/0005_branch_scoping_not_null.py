"""Aislamiento por sucursal para tasas y configuración de precios (paso 2: NOT NULL e índice)."""

import django.db.models.deletion
from django.db import migrations, models


class Migration(migrations.Migration):
    dependencies = [
        ("exchange_rate", "0004_branch_scoping"),
    ]

    operations = [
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
