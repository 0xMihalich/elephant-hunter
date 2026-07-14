from __future__ import annotations
from typing import TYPE_CHECKING

if TYPE_CHECKING:
    from .builder import Builder
    from .table import Table


class FixedSizeBinary:
    _tab: Table
    def __init__(self, buf: bytearray, pos: int = 0) -> None: ...
    @classmethod
    def get_root_as(
        cls,
        buf: bytearray,
        offset: int = 0,
    ) -> FixedSizeBinary: ...
    def bytewidth(self) -> int: ...


def start(builder: Builder) -> None: ...
def add_bytewidth(builder: Builder, bytewidth: int) -> None: ...
def end(builder: Builder) -> int: ...
