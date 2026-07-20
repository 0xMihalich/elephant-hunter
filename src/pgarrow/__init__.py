"""PGCopy to Apache Arrow IPC dump convertor."""

from . import __version__, errors, oid as Oid
from .convertor import PGArrow
from .pgcolumn import PGColumn


__all__ = (
    "Oid",
    "PGArrow",
    "PGColumn",
    "__version__",
    "errors",
)
__author__ = "0xMihalich"
