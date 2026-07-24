from dataclasses import dataclass


@dataclass
class PGColumn:
    """PostgreSQL column metadata."""

    name: str
    oid: int
    precision: int = 0
    scale: int = 0
    nested: int = 0


@dataclass
class CustomPGColumn:
    """PostgreSQL column custom metadata parameters."""

    name: str = ""
    nested: int = 0
