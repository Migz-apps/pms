from django.contrib.admin.apps import AdminConfig


class ConsoleAdminConfig(AdminConfig):
    """The Django admin, with the console's sign-in rules (console.admin_site). In its own
    module: a second app config in console/apps.py would make the console's ambiguous."""

    default_site = "console.admin_site.ConsoleAdminSite"
