from knox.auth import TokenAuthentication

from console import versions


class DeviceTokenAuthentication(TokenAuthentication):
    """The phone app's device tokens (knox), refusing apps older than the minimum version set
    in the console (console.versions). Views an old app still needs, to report its version or
    an error, or to sign out, set `allowed_for_old_apps`."""

    def authenticate(self, request):
        result = super().authenticate(request)
        if result is not None:
            view = (request.parser_context or {}).get("view")
            if not getattr(view, "allowed_for_old_apps", False):
                versions.check_minimum(result[1])
        return result
