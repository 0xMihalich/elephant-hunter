from .arrowlib.builder import Builder
from .pgcolumn import PGColumn


def get_params(
    oid: int,
    precision: int | None,
    scale: int | None,
) -> tuple[int, int, int, bool]: ...
def create_type(
    builder: Builder,
    oid: int,
    precision: int | None,
    scale: int | None,
    nested: int | None,
) -> tuple[int, int, int]: ...
def create_schema(columns: list[PGColumn]) -> bytearray: ...
