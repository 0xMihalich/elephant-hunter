"""PGCopy to Apache Arrow IPC dump convertor."""

from . import errors as Error, oid as Oid, version
from .column import CustomPGColumn, PGColumn
from .connect import ElephantConnect
from .connector import Connector
from .convertor import ElephantHunter


__all__ = (
    "Connector",
    "CustomPGColumn",
    "Error",
    "ElephantConnect",
    "ElephantHunter",
    "Oid",
    "PGColumn",
)
__author__ = "0xMihalich"
__version__ = version.__version__
