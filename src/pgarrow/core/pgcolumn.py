from typing import NamedTuple


class PGColumn(NamedTuple):
    """PostgreSQL column metadata."""

    name: str
    oid: int
    precision: int | None = None
    scale: int | None = None
    nested: int | None = None
