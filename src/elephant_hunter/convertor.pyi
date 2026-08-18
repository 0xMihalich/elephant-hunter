from collections.abc import Generator
from io import BufferedReader, BufferedWriter
from types import TracebackType

from pathlib import Path

from elephant_hunter.column import PGColumn


class ElephantHunter:
    """Convert pgcopy dump to arrow stream."""

    columns: list[PGColumn]
    pgcopy: BufferedReader | Path | str

    def __init__(
        self,
        columns: list[PGColumn],
        pgcopy: BufferedReader | Path | str,
        rows_per_batch: int = 8192,
        zstd_level: int = 3,
        string_uuid: bool = True,
    ) -> None:
        """Class initialization."""

    def __enter__(self) -> "ElephantHunter": ...

    def __exit__(
        self,
        exc_type: type[BaseException] | None,
        exc_val: BaseException | None,
        exc_tb: TracebackType | None,
    ) -> None: ...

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

    @property
    def compressed_size(self) -> str: ...

    @property
    def closed(self) -> bool: ...

    def close(self): ...

    def stream(self) -> Generator[memoryview, None, None]:
        """Generate Apache Arrow Stream."""

    def zstd_stream(self) -> Generator[memoryview, None, None]:
        """Generate zstd compressed Apache Arrow Stream."""

    def read(self, size: int) -> bytes:
        """Read up to size bytes from Arrow stream."""

    def write(
        self,
        path: BufferedWriter | Path | str,
        compressed: bool = False,
    ):
        """Write Arrow Stream to file or fileobj."""
