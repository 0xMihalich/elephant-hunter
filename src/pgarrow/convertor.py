from collections.abc import Generator
from io import BufferedReader, BufferedWriter
from pathlib import Path

from . import errors
from .core import (
    PGColumn,
    PGExtractor,
    create_record_batch,
    create_schema,
    eof_message,
)


class PGArrow:
    """Convert pgcopy dump to arrow stream."""

    columns: list[PGColumn]
    pgcopy: BufferedReader | Path | str
    _extractor: PGExtractor
    _oids: list[int]
    _rows_per_batch: int

    def __init__(
        self,
        columns: list[PGColumn],
        pgcopy: BufferedReader | Path | str,
        rows_per_batch: int = 8192,
    ) -> None:
        """Class initialization."""

        if not any(isinstance(column, PGColumn) for column in columns):
            raise errors.PGArrowValueError(
                "Columns must be list of PGColumn.",
            )

        self.__validate_path(pgcopy)

        if isinstance(pgcopy, Path):
            pgcopy = str(pgcopy)

        self.columns = columns
        self.pgcopy = pgcopy
        self._oids = [column.oid for column in self.columns]
        self.nesting = [column.nested or 0 for column in self.columns]
        self._rows_per_batch = rows_per_batch
        self._extractor = PGExtractor(
            self.pgcopy,
            self._oids,
            self.nesting,
            self._rows_per_batch,
        )

    def __validate_path(self, path: BufferedReader | Path | str) -> None:
        """Validate path object."""

        if not isinstance(path, (BufferedReader, Path, str)):
            raise errors.PGArrowValueError(
                "PGCopy must be fileobject or path.",
            )

    @property
    def num_columns(self) -> int:
        return self._extractor.columns

    @property
    def total_rows(self) -> int:
        return self._extractor.rows

    @property
    def is_finished(self) -> bool:
        return self._extractor.finished

    @property
    def rows_per_batch(self) -> int:
        return self._rows_per_batch

    @rows_per_batch.setter
    def rows_per_batch(self, rows_value: int) -> int:
        self._extractor.set_batch_rows(rows_value)
        return self._rows_per_batch

    def close(self) -> None:
        if not self.is_finished:
            self._extractor.close()

    def stream(self) -> Generator[bytearray | memoryview, None, None]:
        """Generate Apache Arrow Stream."""

        if self.is_finished:
            raise errors.PGArrowError("Stream closed.")

        yield create_schema(self.columns)

        while not self.is_finished:
            self._extractor.compile_batch_buffers()
            yield create_record_batch(self._extractor)
            yield self._extractor.build_body()

        yield eof_message()
        self.close()

    def write(self, path: BufferedWriter | Path | str) -> None:
        """Write Arrow Stream to file or fileobj."""

        if hasattr(path, "write"):
            if not path.writable:
                raise errors.PGArrowValueError("Object not in write mode.")
            fileobj = path
        elif isinstance(path, (Path, str)):
            fileobj = open(path, "wb")
        else:
            raise errors.PGArrowValueError("Path must be fileobj or path.")

        for batch in self.stream():
            fileobj.write(batch)
