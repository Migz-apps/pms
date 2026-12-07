from rest_framework import serializers

from countries.models import Country


class CountrySerializer(serializers.ModelSerializer):
    class Meta:
        model = Country
        fields = (
            "code",
            "name",
            "currency",
            "calling_code",
            "trunk_prefix",
            "national_number_length",
            "mobile_prefixes",
            "languages",
            "default_language",
            "timezone",
            "date_format",
        )
