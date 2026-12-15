"""Checking uploaded lease documents. A PDF is the landlord's evidence, so it is stored
exactly as uploaded once it passes the checks; anything suspicious is refused rather than
"cleaned". Photos of a paper lease go through the property photo checks, which re-save
them without metadata."""

from dataclasses import dataclass

from django.core.files.base import ContentFile
from django.db import transaction
from django.utils.translation import gettext_lazy as _
from pypdf import PdfReader
from pypdf.generic import ArrayObject, DictionaryObject, IndirectObject
from rest_framework.exceptions import ValidationError

from properties import photos
from sync.models import ChangeEvent
from tenancies import audit, services
from tenancies.models import LeaseDocument

MAX_PDF_BYTES = 15 * 1024 * 1024
MAX_PDF_PAGES = 30
MAX_DOCUMENTS_PER_LEASE = 20
# A PDF starts with this marker within its first kilobyte.
PDF_MARKER = b"%PDF-"
PDF_HEADER_BYTES = 1024
# Parts of a PDF that run something or carry other files: never needed in a lease.
ACTIVE_CONTENT = frozenset(
    {"/JavaScript", "/JS", "/OpenAction", "/AA", "/Launch", "/EmbeddedFiles", "/RichMedia", "/XFA"}
)
ACTIVE_ACTIONS = frozenset({"/JavaScript", "/Launch"})
# Bounds the walk through a PDF's objects, so a crafted file cannot keep the server busy.
MAX_PDF_OBJECTS = 100_000


@dataclass
class CheckedDocument:
    kind: str
    content: object
    pages: int
    size_bytes: int


def _invalid(message, code):
    return ValidationError({"file": [message]}, code=code)


def check(upload):
    """The document ready to store, or a ValidationError explaining why it is refused."""
    head = upload.read(PDF_HEADER_BYTES)
    upload.seek(0)
    if PDF_MARKER in head:
        return CheckedDocument(LeaseDocument.Kind.PDF, upload, _check_pdf(upload), upload.size)
    try:
        processed = photos.process(upload)
    except ValidationError:
        raise _invalid(_("Send a PDF, or a JPEG, PNG or WebP photo."), "invalid_document") from None
    return CheckedDocument(LeaseDocument.Kind.PHOTO, processed.image, 1, processed.image.size)


def _check_pdf(upload):
    """The number of pages of an acceptable PDF."""
    if upload.size > MAX_PDF_BYTES:
        raise _invalid(_("A PDF can be at most 15 MB."), "document_too_large")
    try:
        reader = PdfReader(upload)
        if reader.is_encrypted:
            raise _invalid(_("Send the PDF without its password."), "pdf_encrypted")
        pages = len(reader.pages)
        active = _has_active_content(reader)
    except ValidationError:
        raise
    except Exception:
        # pypdf reports damaged or crafted files with many kinds of errors.
        raise _invalid(_("This PDF cannot be read. Send another copy."), "invalid_pdf") from None
    if pages > MAX_PDF_PAGES:
        raise _invalid(_("A PDF can have at most 30 pages."), "too_many_pages")
    if active:
        raise _invalid(
            _("This PDF contains scripts or attachments. Save it again as a plain PDF."),
            "pdf_active_content",
        )
    return pages


def _has_active_content(reader):
    """Walks every object the PDF can reach, including those inside compressed object
    streams (which a byte search would miss)."""
    stack, seen, visited = [reader.trailer], set(), 0
    while stack:
        item = stack.pop()
        if isinstance(item, IndirectObject):
            key = (item.idnum, item.generation)
            if key in seen:
                continue
            seen.add(key)
            item = item.get_object()
        visited += 1
        if visited > MAX_PDF_OBJECTS:
            raise ValueError("PDF too complex")
        if isinstance(item, DictionaryObject):
            if ACTIVE_CONTENT & set(item.keys()) or item.get("/S") in ACTIVE_ACTIONS:
                return True
            stack.extend(item.values())
        elif isinstance(item, ArrayObject):
            stack.extend(item)
    return False


def add(request, actor, lease, upload):
    """Adds a document to a lease. Documents are always optional."""
    services.require_tenant_manager(actor)
    checked = check(upload)
    with transaction.atomic():
        # Locks the lease, so two uploads at once cannot pass the limit.
        type(lease).objects.select_for_update().get(pk=lease.pk)
        count = LeaseDocument.objects.filter(lease=lease).count()
        if count >= MAX_DOCUMENTS_PER_LEASE:
            raise _invalid(
                _("A lease can have at most %(count)s documents.")
                % {"count": MAX_DOCUMENTS_PER_LEASE},
                "too_many_documents",
            )
        document = LeaseDocument(
            organisation=actor.organisation,
            lease=lease,
            kind=checked.kind,
            pages=checked.pages,
            size_bytes=checked.size_bytes,
            position=count,
            uploaded_by=request.user,
        )
        name = "lease.pdf" if checked.kind == LeaseDocument.Kind.PDF else "lease.jpg"
        document.file.save(name, _as_file(checked.content), save=False)
        try:
            document.save()
            audit.created(request, document)
            services.notify(request, document, ChangeEvent.Kind.CREATED, audit.snapshot(document))
        except Exception:
            services.remove_files([document.file.name])
            raise
    return document


def _as_file(content):
    if isinstance(content, ContentFile):
        return content
    # Checking the PDF read through it: store it from its first byte.
    content.seek(0)
    return ContentFile(content.read())
