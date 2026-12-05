from django.db import migrations

# PostgreSQL 17 has no built-in UUIDv7 (it arrives in PostgreSQL 18). This builds one
# per RFC 9562: the first 48 bits are the Unix time in milliseconds, then the version
# bits are switched from 4 to 7 on top of a random UUID (the variant bits already match).
CREATE_FUNCTION = """
CREATE OR REPLACE FUNCTION uuid_generate_v7() RETURNS uuid
LANGUAGE sql VOLATILE PARALLEL SAFE AS $$
    SELECT encode(
        set_bit(
            set_bit(
                overlay(
                    uuid_send(gen_random_uuid())
                    PLACING substring(
                        int8send(floor(extract(epoch FROM clock_timestamp()) * 1000)::bigint)
                        FROM 3
                    )
                    FROM 1 FOR 6
                ),
                52, 1
            ),
            53, 1
        ),
        'hex'
    )::uuid
$$;
"""

DROP_FUNCTION = "DROP FUNCTION IF EXISTS uuid_generate_v7();"


class Migration(migrations.Migration):
    initial = True

    dependencies = []

    operations = [migrations.RunSQL(CREATE_FUNCTION, reverse_sql=DROP_FUNCTION)]
