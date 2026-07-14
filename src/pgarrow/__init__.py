"""PGCopy to Apache Arrow IPC dump convertor."""

from . import __version__, errors, oid as Oid
from .convertor import PGArrow
from .core import PGColumn, PGExtractor


__all__ = (
    "Oid",
    "PGArrow",
    "PGColumn",
    "PGExtractor",
    "__version__",
    "errors",
)
__author__ = "0xMihalich"
