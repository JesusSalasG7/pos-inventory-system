"""Sincroniza la tasa activa con la del BCV en las sucursales en modo BCV."""

from typing import Any

from django.core.management.base import BaseCommand, CommandError

from apps.exchange_rate.services import bcv_rate_service
from core.exceptions import DomainError


class Command(BaseCommand):
    help = "Registra la tasa del BCV en las sucursales activas en modo BCV."

    def add_arguments(self, parser: Any) -> None:
        parser.add_argument(
            "--branch",
            type=str,
            default=None,
            help="Sincroniza solo la sucursal indicada.",
        )

    def handle(self, *args: Any, **options: Any) -> None:
        branch: str | None = options["branch"]
        try:
            if branch:
                results = {
                    branch.strip().upper(): bcv_rate_service.sync_active_rate(branch.upper())
                }
            else:
                results = bcv_rate_service.sync_all_bcv_branches()
        except DomainError as exc:
            # Código de salida distinto de cero: cron puede avisar del fallo.
            raise CommandError(exc.detail) from exc

        updated = {code: rate for code, rate in results.items() if rate is not None}
        if not updated:
            self.stdout.write("La tasa del BCV no cambió en ninguna sucursal en modo BCV.")
            return
        for code, created in updated.items():
            self.stdout.write(
                self.style.SUCCESS(
                    f"[{code}] Tasa del BCV registrada: {created.usd_to_ves_rate} VES/USD "
                    f"(corresponde al {created.effective_date:%d/%m/%Y})."
                )
            )
