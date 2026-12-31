from django.contrib import admin
from django.http import HttpRequest

from apps.exchange_rate.models import ExchangeRate, PricingSettings


@admin.register(ExchangeRate)
class ExchangeRateAdmin(admin.ModelAdmin):
    list_display = (
        "branch",
        "usd_to_ves_rate",
        "source",
        "effective_date",
        "created_by",
        "created_at",
    )
    list_filter = ("branch", "source", "created_by")
    date_hierarchy = "created_at"


@admin.register(PricingSettings)
class PricingSettingsAdmin(admin.ModelAdmin):
    list_display = ("branch", "rate_mode", "round_ves_up", "updated_at")
    list_filter = ("branch",)

    def has_delete_permission(self, request: HttpRequest, obj: object = None) -> bool:
        return False
