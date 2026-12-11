"""Checking and re-encoding uploaded photos. Every upload is decoded and saved again as a
new JPEG, so stored photos carry no metadata (such as the phone's GPS position) and stay
small for slow connections. Phones already shrink photos; this is the safety net."""

import io
from dataclasses import dataclass

from django.core.files.base import ContentFile
from django.core.files.storage import default_storage
from django.utils.translation import gettext_lazy as _
from PIL import Image, ImageOps, UnidentifiedImageError
from rest_framework.exceptions import ValidationError

from properties.models import Building, PropertyPhoto, Unit

MAX_UPLOAD_BYTES = 10 * 1024 * 1024
# A 50-megapixel camera photo still fits; far larger images could exhaust the server's memory.
MAX_PIXELS = 60_000_000
ACCEPTED_FORMATS = ("JPEG", "PNG", "WEBP")
FULL_SIZE = 1600
THUMBNAIL_SIZE = 400
FULL_QUALITY = 82
THUMBNAIL_QUALITY = 75
MAX_PHOTOS_PER_PLACE = 20


@dataclass
class ProcessedPhoto:
    image: ContentFile
    thumbnail: ContentFile
    width: int
    height: int


def _invalid(message, code):
    return ValidationError({"photo": [message]}, code=code)


def process(upload):
    """The photo re-encoded in two sizes, or a ValidationError for anything else."""
    if upload.size > MAX_UPLOAD_BYTES:
        raise _invalid(_("A photo can be at most 10 MB."), "photo_too_large")
    try:
        # verify() checks the whole file without decoding it; the image must then be reopened.
        with Image.open(upload, formats=ACCEPTED_FORMATS) as probe:
            probe.verify()
        upload.seek(0)
        with Image.open(upload, formats=ACCEPTED_FORMATS) as image:
            if image.width * image.height > MAX_PIXELS:
                raise _invalid(_("This photo is too large. Send a smaller one."), "photo_too_large")
            image.load()
            picture = _flattened(ImageOps.exif_transpose(image))
    except (UnidentifiedImageError, Image.DecompressionBombError, OSError, SyntaxError, ValueError):
        raise _invalid(_("Send a JPEG, PNG or WebP photo."), "invalid_photo") from None
    full, (width, height) = _jpeg(picture, FULL_SIZE, FULL_QUALITY)
    thumbnail, _size = _jpeg(picture, THUMBNAIL_SIZE, THUMBNAIL_QUALITY)
    return ProcessedPhoto(image=full, thumbnail=thumbnail, width=width, height=height)


def _flattened(image):
    """RGB, with transparent areas (PNG, WebP) on white."""
    if image.mode in ("RGBA", "LA") or (image.mode == "P" and "transparency" in image.info):
        rgba = image.convert("RGBA")
        background = Image.new("RGB", rgba.size, "white")
        background.paste(rgba, mask=rgba.getchannel("A"))
        return background
    return image.convert("RGB")


def _jpeg(picture, longest_side, quality):
    copy = picture.copy()
    copy.thumbnail((longest_side, longest_side), Image.Resampling.LANCZOS)
    # Nothing from the original file is carried over: no EXIF, XMP, comment or profile.
    copy.info = {}
    buffer = io.BytesIO()
    copy.save(buffer, format="JPEG", quality=quality, optimize=True)
    return ContentFile(buffer.getvalue()), copy.size


def files_of(instance):
    """Stored files that go with a record, to remove once its deletion is committed."""
    if isinstance(instance, PropertyPhoto):
        photos = [instance]
    elif isinstance(instance, Unit):
        photos = PropertyPhoto.objects.filter(unit=instance)
    elif isinstance(instance, Building):
        photos = PropertyPhoto.objects.filter(building=instance) | PropertyPhoto.objects.filter(
            unit__building=instance
        )
    else:
        return []
    return [name for photo in photos for name in (photo.image.name, photo.thumbnail.name)]


def remove_files(names):
    for name in names:
        default_storage.delete(name)
