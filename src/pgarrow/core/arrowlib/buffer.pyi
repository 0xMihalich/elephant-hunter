from typing import TYPE_CHECKING

if TYPE_CHECKING:
    from .builder import Builder
    from .table import Table


class Buffer:
    _tab: Table
    def __init__(self, buf: bytearray, pos: int) -> None: ...
    @classmethod
    def size_of(cls) -> int: ...
    def offset(self) -> int: ...
    def length(self) -> int: ...


def create_buffer(builder: Builder, offset: int, length: int) -> int: ...
