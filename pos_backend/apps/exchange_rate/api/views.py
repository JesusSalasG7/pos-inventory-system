"""Vistas de la tasa de cambio por sucursal. Sin lógica de negocio ni ORM."""

from drf_spectacular.types import OpenApiTypes
from drf_spectacular.utils import OpenApiParameter, extend_schema
from rest_framework import status
from rest_framework.generics import GenericAPIView
from rest_framework.permissions import BasePermission
from rest_framework.request import Request
from rest_framework.response import Response
from rest_framework.views import APIView

from apps.exchange_rate.api.serializers import (
    BcvRateSerializer,
    ExchangeRateCreateSerializer,
    ExchangeRateSerializer,
    PricingSettingsSerializer,
    PricingSettingsUpdateSerializer,
)
from apps.exchange_rate.services import (
    bcv_rate_service,
    exchange_rate_service,
    pricing_settings_service,
)
from core.branch_scope import resolve_branch
from core.permissions import HasBranchAccess, IsManager, IsSupervisorOrManager

BRANCH_PARAMETER = OpenApiParameter(
    "branch",
    OpenApiTypes.STR,
    description="Código de la sucursal. Por defecto, la asignada al usuario.",
)


def _requested_branch(request: Request, explicit: str | None = None) -> str | None:
    if explicit:
        return explicit
    if isinstance(request.data, dict):
        body_branch = request.data.get("branch")
        if body_branch:
            return str(body_branch)
    return request.query_params.get("branch")


class ExchangeRateListCreateView(GenericAPIView):
    serializer_class = ExchangeRateSerializer
    filter_backends = []

    def get_permissions(self) -> list[BasePermission]:
        if self.request.method == "GET":
            return [IsSupervisorOrManager(), HasBranchAccess()]
        return [IsManager(), HasBranchAccess()]

    @extend_schema(
        operation_id="exchange_rates_list",
        parameters=[BRANCH_PARAMETER],
        responses=ExchangeRateSerializer(many=True),
        tags=["exchange-rates"],
    )
    def get(self, request: Request) -> Response:
        """Histórico de tasas de la sucursal, de la más reciente a la más antigua."""
        branch = resolve_branch(request.user, request.query_params.get("branch"))
        page = self.paginate_queryset(exchange_rate_service.list_rates(branch))
        return self.get_paginated_response(ExchangeRateSerializer(page, many=True).data)

    @extend_schema(
        operation_id="exchange_rates_create",
        request=ExchangeRateCreateSerializer,
        responses={201: ExchangeRateSerializer},
        tags=["exchange-rates"],
    )
    def post(self, request: Request) -> Response:
        """Registra una nueva tasa manual en la sucursal, que pasa a ser su activa."""
        serializer = ExchangeRateCreateSerializer(data=request.data)
        serializer.is_valid(raise_exception=True)
        branch = resolve_branch(
            request.user, _requested_branch(request, serializer.validated_data.get("branch"))
        )
        rate = exchange_rate_service.register_rate(
            branch=branch,
            usd_to_ves_rate=serializer.validated_data["usd_to_ves_rate"],
            user=request.user,
        )
        return Response(ExchangeRateSerializer(rate).data, status=status.HTTP_201_CREATED)


class CurrentExchangeRateView(APIView):
    permission_classes = [IsSupervisorOrManager, HasBranchAccess]

    @extend_schema(
        operation_id="exchange_rates_current",
        parameters=[BRANCH_PARAMETER],
        responses=ExchangeRateSerializer,
        tags=["exchange-rates"],
    )
    def get(self, request: Request) -> Response:
        """Tasa activa de la sucursal. Responde 409 `exchange_rate_not_set` si no hay ninguna."""
        branch = resolve_branch(request.user, request.query_params.get("branch"))
        return Response(ExchangeRateSerializer(exchange_rate_service.get_active_rate(branch)).data)


class BcvRateSyncView(APIView):
    permission_classes = [IsManager, HasBranchAccess]

    @extend_schema(
        operation_id="exchange_rates_bcv_sync",
        parameters=[BRANCH_PARAMETER],
        request=None,
        responses={200: ExchangeRateSerializer, 201: ExchangeRateSerializer},
        tags=["exchange-rates"],
    )
    def post(self, request: Request) -> Response:
        """Sincroniza ahora la tasa activa de la sucursal con la del BCV."""
        branch = resolve_branch(request.user, _requested_branch(request))
        created = bcv_rate_service.sync_active_rate(branch)
        if created is not None:
            return Response(ExchangeRateSerializer(created).data, status=status.HTTP_201_CREATED)
        return Response(ExchangeRateSerializer(exchange_rate_service.get_active_rate(branch)).data)


class BcvRateView(APIView):
    permission_classes = [IsSupervisorOrManager]

    @extend_schema(
        operation_id="exchange_rates_bcv",
        responses=BcvRateSerializer,
        tags=["exchange-rates"],
    )
    def get(self, request: Request) -> Response:
        """Tasa oficial del BCV (compartida), solo como referencia."""
        return Response(BcvRateSerializer(bcv_rate_service.get_bcv_rate_or_fail()).data)


class PricingSettingsView(APIView):
    def get_permissions(self) -> list[BasePermission]:
        if self.request.method == "GET":
            return [IsSupervisorOrManager(), HasBranchAccess()]
        return [IsManager(), HasBranchAccess()]

    @extend_schema(
        operation_id="pricing_settings_retrieve",
        parameters=[BRANCH_PARAMETER],
        responses=PricingSettingsSerializer,
        tags=["pricing-settings"],
    )
    def get(self, request: Request) -> Response:
        """Modo de tasa y redondeo en bolívares vigentes de la sucursal."""
        branch = resolve_branch(request.user, request.query_params.get("branch"))
        return Response(
            PricingSettingsSerializer(pricing_settings_service.get_settings(branch)).data
        )

    @extend_schema(
        operation_id="pricing_settings_partial_update",
        request=PricingSettingsUpdateSerializer,
        responses=PricingSettingsSerializer,
        tags=["pricing-settings"],
    )
    def patch(self, request: Request) -> Response:
        """Cambia el modo de tasa o el redondeo en la sucursal."""
        serializer = PricingSettingsUpdateSerializer(data=request.data, partial=True)
        serializer.is_valid(raise_exception=True)
        data = dict(serializer.validated_data)
        branch = resolve_branch(request.user, _requested_branch(request, data.pop("branch", None)))
        settings = pricing_settings_service.update_settings(branch, **data)
        return Response(PricingSettingsSerializer(settings).data)
