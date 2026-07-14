from __future__ import annotations
from enum import IntEnum
from typing import TYPE_CHECKING

if TYPE_CHECKING:
    from .builder import Builder
    from .table import Table


class DateUnit(IntEnum):
    DAY = 0
    MILLISECOND = 1


class Date:
    _tab: Table
    def __init__(self, buf: bytearray, pos: int = 0) -> None: ...
    @classmethod
    def get_root_as(cls, buf: bytearray, offset: int = 0) -> Date: ...
    def unit(self) -> int: ...


def start(builder: Builder) -> None: ...
def add_unit(builder: Builder, unit: int) -> None: ...
def end(builder: Builder) -> int: ...
