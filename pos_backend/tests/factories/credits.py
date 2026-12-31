import factory

from apps.credits.models import Customer

from .branches import VILLA_LIBERTAD, BranchCodeMixin


class CustomerFactory(BranchCodeMixin, factory.django.DjangoModelFactory):
    class Meta:
        model = Customer

    branch = VILLA_LIBERTAD
    name = factory.Sequence(lambda n: f"Cliente {n}")
    tax_id = factory.Sequence(lambda n: f"V-{1000 + n}")
    credit_days = 7
