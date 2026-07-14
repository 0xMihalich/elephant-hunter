from typing import TYPE_CHECKING

if TYPE_CHECKING:
    from .builder import Builder
    from .table import Table


class FieldNode:
    _tab: Table
    def __init__(self, buf: bytearray, pos: int) -> None: ...
    @classmethod
    def size_of(cls) -> int: ...
    def length(self) -> None: ...
    def null_count(self) -> None: ...


def create_field_node(builder: Builder, length: int, null_count: int) -> int: ...  # noqa: E501
