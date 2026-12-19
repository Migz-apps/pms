from django.apps import AppConfig


class NotificationsConfig(AppConfig):
    default_auto_field = "django.db.models.BigAutoField"
    name = "notifications"

    def ready(self):
        from notifications import rules
        from sync import events

        if rules.on_change not in events.LISTENERS:
            events.LISTENERS.append(rules.on_change)
