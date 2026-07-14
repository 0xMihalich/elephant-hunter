from __future__ import annotations
from typing import TYPE_CHECKING

if TYPE_CHECKING:
    from .builder import Builder
    from .table import Table


class Binary:
    _tab: Table
    def __init__(self, buf: bytearray, pos: int) -> None: ...
    @classmethod
    def get_root_as(cls, buf: bytearray, offset: int = 0) -> Binary: ...


def start(builder: Builder) -> None: ...
def end(builder: Builder) -> int: ...
