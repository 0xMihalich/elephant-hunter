from collections.abc import Generator
from io import BufferedReader, BufferedWriter
from pathlib import Path

from elephant_hunter.pgcolumn import PGColumn


class ElephantHunter:
    """Convert pgcopy dump to arrow stream."""

    columns: list[PGColumn]
    pgcopy: BufferedReader | Path | str

    def __init__(
        self,
        columns: list[PGColumn],
        pgcopy: BufferedReader | Path | str,
        rows_per_batch: int = 8192,
    ) -> None:
        """Class initialization."""

    def __repr__(self) -> str: ...

    def __validate_path(self, path: BufferedReader | Path | str):
        """Validate path object."""

    @property
    def num_columns(self) -> int: ...

    @property
    def total_rows(self) -> int: ...

    @property
    def total_batches(self) -> int: ...

    @property
    def is_finished(self) -> bool: ...

    @property
    def rows_per_batch(self) -> int: ...

    @rows_per_batch.setter
    def rows_per_batch(self, rows_value: int): ...

    @property
    def total_size(self) -> str: ...

    def close(self): ...

    def stream(self) -> Generator[memoryview, None, None]:
        """Generate Apache Arrow Stream."""

    def write(self, path: BufferedWriter | Path | str):
        """Write Arrow Stream to file or fileobj."""
