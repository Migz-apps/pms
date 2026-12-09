import os

from django.core.wsgi import get_wsgi_application

os.environ.setdefault("DJANGO_SETTINGS_MODULE", "config.settings")

application = get_wsgi_application()

# Only the real server loads this module (tests do not): refuse to start with a sender that
# would write sign-in codes to the log.
from accounts.senders import check_production_sender  # noqa: E402

check_production_sender()
