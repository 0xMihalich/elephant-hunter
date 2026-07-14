from __future__ import annotations
from enum import IntEnum
from typing import TYPE_CHECKING

if TYPE_CHECKING:
    from .builder import Builder
    from .table import Table


class Precision(IntEnum):
    HALF = 0
    SINGLE = 1
    DOUBLE = 2


class FloatingPoint:
    _tab: Table
    def __init__(self, buf: bytearray, pos: int = 0) -> None: ...
    @classmethod
    def get_root_as(
        cls,
        buf: bytearray,
        offset: int = 0,
    ) -> FloatingPoint: ...
    def precision(self) -> int: ...


def start(builder: Builder) -> None: ...
def add_precision(builder: Builder, precision: int) -> None: ...
def end(builder: Builder) -> int: ...
