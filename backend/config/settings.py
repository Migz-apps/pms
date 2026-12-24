"""Django settings. Values come from environment variables or backend/.env (never committed)."""

from datetime import timedelta
from pathlib import Path

import django.conf.locale
import environ

BASE_DIR = Path(__file__).resolve().parent.parent

env = environ.Env(DJANGO_DEBUG=(bool, False))
environ.Env.read_env(BASE_DIR / ".env")

SECRET_KEY = env("DJANGO_SECRET_KEY")
DEBUG = env("DJANGO_DEBUG")
ALLOWED_HOSTS = env.list("DJANGO_ALLOWED_HOSTS", default=[])

INSTALLED_APPS = [
    # The Django admin, reached only through a console session (console.admin_site).
    "console.admin_apps.ConsoleAdminConfig",
    "django.contrib.auth",
    "django.contrib.contenttypes",
    "django.contrib.sessions",
    "django.contrib.messages",
    "django.contrib.staticfiles",
    "django.contrib.postgres",
    "rest_framework",
    "knox",
    "core",
    "accounts",
    "countries",
    "organisations",
    "properties",
    "tenancies",
    "ledger",
    "billing",
    "maintenance",
    "expenses",
    "tasks",
    "reports",
    "imports",
    "audit",
    "sync",
    "notifications",
    "monitoring",
    "console",
]

AUTH_USER_MODEL = "accounts.User"
# Password sign-in, used only by the admin pages; app users sign in with one-time codes.
AUTHENTICATION_BACKENDS = ["accounts.backends.PhoneOrEmailBackend"]
# Django warns when the sign-in field is not unique. The phone is encrypted, so its
# fingerprint column carries the uniqueness instead (see accounts.encryption).
SILENCED_SYSTEM_CHECKS = ["auth.W004"]

# Phone numbers and emails are encrypted with these keys. FIELD_ENCRYPTION_KEYS lists every
# key that can decrypt, newest first (the first one encrypts), so keys can be rotated.
# Losing them makes the stored contact details unreadable: keep a copy outside this machine.
FIELD_ENCRYPTION_KEYS = env.list("FIELD_ENCRYPTION_KEYS")
FIELD_FINGERPRINT_KEY = env("FIELD_FINGERPRINT_KEY")

# How one-time sign-in codes are delivered: "log" writes them to the server log (development
# only; production refuses to start with it). SMS and email providers are added later.
SIGN_IN_CODE_SENDER = env("SIGN_IN_CODE_SENDER", default="log")
# How push notifications are sent: "log" (development), "memory" (tests) or "fcm" (Firebase
# Cloud Messaging, signed in with the service account file, kept outside the repo).
PUSH_SENDER = env("PUSH_SENDER", default="log")
FCM_SERVICE_ACCOUNT_FILE = env("FCM_SERVICE_ACCOUNT_FILE", default="")
# Safety net against SMS fraud: codes sent per day across the whole platform.
SIGN_IN_CODES_DAILY_LIMIT = env.int("SIGN_IN_CODES_DAILY_LIMIT", default=2000)

# Where "Find" looks up addresses and building names (properties.address_lookup):
# "nominatim" (OpenStreetMap's public search) or "off".
ADDRESS_LOOKUP = env("ADDRESS_LOOKUP", default="nominatim")
# OpenStreetMap requires every app to name itself when using its search.
ADDRESS_LOOKUP_USER_AGENT = env(
    "ADDRESS_LOOKUP_USER_AGENT", default="pms-property-management/0.1 (development)"
)

MIDDLEWARE = [
    # First, so every response and log line carries the request ID.
    "core.request_id.RequestIdMiddleware",
    # Next, so its timing covers everything else the request goes through.
    "monitoring.middleware.TimingMiddleware",
    "django.middleware.security.SecurityMiddleware",
    "django.contrib.sessions.middleware.SessionMiddleware",
    # Answers in the language the app asks for (Accept-Language), English otherwise.
    "django.middleware.locale.LocaleMiddleware",
    "django.middleware.common.CommonMiddleware",
    "django.middleware.csrf.CsrfViewMiddleware",
    "django.contrib.auth.middleware.AuthenticationMiddleware",
    "django.contrib.messages.middleware.MessageMiddleware",
    "django.middleware.clickjacking.XFrameOptionsMiddleware",
]

ROOT_URLCONF = "config.urls"

TEMPLATES = [
    {
        "BACKEND": "django.template.backends.django.DjangoTemplates",
        "DIRS": [],
        "APP_DIRS": True,
        "OPTIONS": {
            "context_processors": [
                "django.template.context_processors.request",
                "django.contrib.auth.context_processors.auth",
                "django.contrib.messages.context_processors.messages",
            ],
        },
    },
]

WSGI_APPLICATION = "config.wsgi.application"

DATABASES = {"default": env.db("DATABASE_URL")}
# Installing PostGIS needs a superuser, so test databases are cloned from a
# template that already has it (created once by hand, see README).
DATABASES["default"]["TEST"] = {
    "TEMPLATE": env("DATABASE_TEST_TEMPLATE", default="template_postgis"),
}
# What the platform records about itself (errors, timings, job runs) goes through a second
# connection to the same database that commits at once, so a record survives the rollback of
# whatever failed (monitoring.recording). It stays open between requests to keep them cheap.
DATABASES["monitoring"] = {
    **DATABASES["default"],
    "CONN_MAX_AGE": 600,
    "CONN_HEALTH_CHECKS": True,
    "TEST": {"MIRROR": "default"},
}
MONITORING_ENABLED = env.bool("MONITORING_ENABLED", default=True)

AUTH_PASSWORD_VALIDATORS = [
    {"NAME": "django.contrib.auth.password_validation.UserAttributeSimilarityValidator"},
    # Passwords are used by the platform team only, in the console, with a code as well.
    {
        "NAME": "django.contrib.auth.password_validation.MinimumLengthValidator",
        "OPTIONS": {"min_length": 12},
    },
    {"NAME": "django.contrib.auth.password_validation.CommonPasswordValidator"},
    {"NAME": "django.contrib.auth.password_validation.NumericPasswordValidator"},
]

LANGUAGE_CODE = "en"
LANGUAGES = [("en", "English"), ("fr", "Français"), ("rw", "Ikinyarwanda")]
LOCALE_PATHS = [BASE_DIR / "locale"]
# Django ships no Kinyarwanda, so it is registered here; its texts come from LOCALE_PATHS.
django.conf.locale.LANG_INFO["rw"] = {
    "bidi": False,
    "code": "rw",
    "name": "Kinyarwanda",
    "name_local": "Ikinyarwanda",
}
# Country whose rules apply to national phone numbers when no other country is known.
DEFAULT_COUNTRY_CODE = env("DEFAULT_COUNTRY_CODE", default="RW")
TIME_ZONE = "Africa/Kigali"
USE_I18N = True
USE_TZ = True

STATIC_URL = "static/"
STATIC_ROOT = BASE_DIR / "staticfiles"
# Uploaded files (property photos). Never served as public links: the API serves each file
# to members of its organisation only. Production moves them to object storage.
MEDIA_ROOT = env.path("MEDIA_ROOT", default=BASE_DIR / "media")

DEFAULT_AUTO_FIELD = "django.db.models.BigAutoField"

SESSION_COOKIE_SECURE = not DEBUG
CSRF_COOKIE_SECURE = not DEBUG

# Browser sessions exist only for the platform console (console.permissions): they end after
# 30 minutes without use (renewed on each request) and 12 hours after signing in. Cookies are
# never sent from other sites; the session cookie is never readable by the page's code.
SESSION_COOKIE_AGE = 30 * 60
SESSION_SAVE_EVERY_REQUEST = True
SESSION_COOKIE_SAMESITE = "Strict"
CSRF_COOKIE_SAMESITE = "Strict"
CONSOLE_SESSION_MAX_AGE = timedelta(hours=12)
# Where the admin's sign-in page sends people: the console signs them in.
CONSOLE_URL = env("CONSOLE_URL", default="/")
# Addresses the console is served from when they differ from the API's (development proxy).
CSRF_TRUSTED_ORIGINS = env.list("DJANGO_CSRF_TRUSTED_ORIGINS", default=[])

REST_FRAMEWORK = {
    # Only device tokens from one-time-code sign-in, refused for apps older than the minimum
    # version; no browser sessions or passwords (the console's own views use its session).
    "DEFAULT_AUTHENTICATION_CLASSES": ["accounts.authentication.DeviceTokenAuthentication"],
    # Closed by default: every endpoint must opt in to public access explicitly.
    "DEFAULT_PERMISSION_CLASSES": ["rest_framework.permissions.IsAuthenticated"],
    "DEFAULT_RENDERER_CLASSES": ["rest_framework.renderers.JSONRenderer"],
    "EXCEPTION_HANDLER": "core.api.errors.problem_exception_handler",
    "DEFAULT_PAGINATION_CLASS": "core.api.pagination.NewestFirstCursorPagination",
}

# One token per signed-in device (accounts.DeviceToken), stored hashed. It lasts until
# 90 days without use; each use extends it, at most one database write an hour.
KNOX_TOKEN_MODEL = "accounts.DeviceToken"  # noqa: S105 (a model name)
REST_KNOX = {
    "TOKEN_TTL": timedelta(days=90),
    "AUTO_REFRESH": True,
    "MIN_REFRESH_INTERVAL": 3600,
    "AUTH_HEADER_PREFIX": "Bearer",
}

LOGGING = {
    "version": 1,
    "disable_existing_loggers": False,
    "filters": {"request_id": {"()": "core.request_id.RequestIdLogFilter"}},
    "formatters": {
        "standard": {"format": "%(asctime)s %(levelname)s [%(request_id)s] %(name)s: %(message)s"}
    },
    "handlers": {
        "console": {
            "class": "logging.StreamHandler",
            "filters": ["request_id"],
            "formatter": "standard",
        },
        # Errors logged with their exception, for the console's Errors page.
        "errors_page": {
            "class": "monitoring.log_handler.DatabaseErrorHandler",
            "filters": ["request_id"],
            "level": "ERROR",
        },
    },
    "root": {"handlers": ["console", "errors_page"], "level": "INFO"},
}
