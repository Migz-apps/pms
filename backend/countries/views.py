from rest_framework import generics
from rest_framework.permissions import AllowAny

from countries.models import Country
from countries.serializers import CountrySerializer


class PublicCountryMixin:
    """Country settings are public: the app needs them before anyone signs in."""

    queryset = Country.objects.all()
    serializer_class = CountrySerializer
    authentication_classes = ()
    permission_classes = (AllowAny,)


class CountryList(PublicCountryMixin, generics.ListAPIView):
    # A handful of rows: always returned in full.
    pagination_class = None


class CountryDetail(PublicCountryMixin, generics.RetrieveAPIView):
    lookup_field = "code"
