"""Permite que un usuario tenga una caja abierta independiente por sucursal."""

from django.db import migrations, models


class Migration(migrations.Migration):

    dependencies = [
        ("cash_sessions", "0002_alter_cashsession_branch"),
    ]

    operations = [
        migrations.RemoveConstraint(
            model_name="cashsession",
            name="unique_open_cash_session_per_user",
        ),
        migrations.AddConstraint(
            model_name="cashsession",
            constraint=models.UniqueConstraint(
                condition=models.Q(("closed_at__isnull", True)),
                fields=("user", "branch"),
                name="unique_open_cash_session_per_user_and_branch",
            ),
        ),
    ]
