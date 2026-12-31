"""Aislamiento por sucursal para categorías, productos e inventario (paso 2: NOT NULL y unique)."""

import django.db.models.deletion
from django.db import migrations, models


class Migration(migrations.Migration):
    dependencies = [
        ("inventory", "0009_branch_scoping"),
    ]

    operations = [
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
