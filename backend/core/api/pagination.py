from rest_framework.pagination import CursorPagination

DEFAULT_PAGE_SIZE = 50
MAX_PAGE_SIZE = 200


class NewestFirstCursorPagination(CursorPagination):
    """Lists page by an opaque cursor, newest first.

    Unlike page numbers, a cursor never repeats or skips records when new ones arrive while
    someone scrolls. IDs are time-ordered (UUIDv7), so they give a stable newest-first order.
    """

    ordering = "-id"
    page_size = DEFAULT_PAGE_SIZE
    page_size_query_param = "page_size"
    max_page_size = MAX_PAGE_SIZE
