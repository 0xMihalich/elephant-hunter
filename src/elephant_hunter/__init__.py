"""PGCopy to Apache Arrow IPC dump convertor."""

from . import errors as Error, oid as Oid, version
from .column import CustomPGColumn, PGColumn
from .connector import ElephantConnect, PGConnector
from .convertor import ElephantHunter


__all__ = (
    "CustomPGColumn",
    "Error",
    "ElephantConnect",
    "ElephantHunter",
    "Oid",
    "PGColumn",
    "PGConnector",
)
__author__ = "0xMihalich"
__version__ = version.__version__
