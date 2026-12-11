from rest_framework import serializers

from sync.handlers import HANDLERS

MAX_CHANGES_PER_PUSH = 200


class FieldChangeSerializer(serializers.Serializer):
    # Null is a value like any other: a field that is empty or being cleared.
    value = serializers.JSONField(allow_null=True)
    # The value the phone had before the edit (updates only).
    base = serializers.JSONField(required=False, allow_null=True)


class MutationSerializer(serializers.Serializer):
    id = serializers.UUIDField(help_text="Change ID made by the phone; repeats are ignored.")
    entity = serializers.ChoiceField(choices=sorted(HANDLERS))
    op = serializers.ChoiceField(choices=("create", "update", "delete"))
    record_id = serializers.CharField(max_length=64, help_text="Real ID, or temporary for creates.")
    organisation = serializers.CharField(max_length=64, required=False, allow_null=True)
    edited_at = serializers.IntegerField(min_value=0, help_text="Phone clock, ms.")
    fields = serializers.DictField(child=FieldChangeSerializer(), required=False, default=dict)


class PushSerializer(serializers.Serializer):
    sent_at = serializers.IntegerField(min_value=0, help_text="Phone clock when sending, ms.")
    mutations = serializers.ListField(
        child=MutationSerializer(), min_length=1, max_length=MAX_CHANGES_PER_PUSH
    )
