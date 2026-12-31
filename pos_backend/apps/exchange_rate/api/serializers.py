from rest_framework import serializers

from apps.exchange_rate.models import ExchangeRate, PricingSettings


class ExchangeRateSerializer(serializers.ModelSerializer):
    branch = serializers.CharField(source="branch_id", read_only=True)

    class Meta:
        model = ExchangeRate
        fields = [
            "id",
            "branch",
            "usd_to_ves_rate",
            "source",
            "effective_date",
            "created_by",
            "created_at",
        ]
        read_only_fields = ["id", "branch", "source", "effective_date", "created_by", "created_at"]


class ExchangeRateCreateSerializer(serializers.Serializer):
    branch = serializers.CharField(max_length=20, required=False)
    usd_to_ves_rate = serializers.DecimalField(max_digits=14, decimal_places=4)


class BcvRateSerializer(serializers.Serializer):
    """Tasa oficial del BCV obtenida de la fuente externa (solo lectura)."""

    rate = serializers.DecimalField(max_digits=14, decimal_places=4, read_only=True)
    updated_at = serializers.DateTimeField(read_only=True)


class PricingSettingsSerializer(serializers.ModelSerializer):
    branch = serializers.CharField(source="branch_id", read_only=True)

    class Meta:
        model = PricingSettings
        fields = ["branch", "rate_mode", "round_ves_up"]
        read_only_fields = ["branch"]


class PricingSettingsUpdateSerializer(serializers.Serializer):
    branch = serializers.CharField(max_length=20, required=False)
    rate_mode = serializers.ChoiceField(
        choices=PricingSettings._meta.get_field("rate_mode").choices,
        required=False,
    )
    round_ves_up = serializers.BooleanField(required=False)
