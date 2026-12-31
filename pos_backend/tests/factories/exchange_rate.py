from decimal import Decimal

import factory

from apps.exchange_rate.models import ExchangeRate

from .branches import VILLA_LIBERTAD, BranchCodeMixin
from .users import UserFactory


class ExchangeRateFactory(BranchCodeMixin, factory.django.DjangoModelFactory):
    class Meta:
        model = ExchangeRate

    branch = VILLA_LIBERTAD
    usd_to_ves_rate = Decimal("150.0000")
    created_by = factory.SubFactory(UserFactory)
