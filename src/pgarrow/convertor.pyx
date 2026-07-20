from collections.abc import Generator
from io import BufferedReader, BufferedWriter
from pathlib import Path

from pgarrow.errors import PGArrowError, PGArrowValueError
from pgarrow.pgcolumn import PGColumn

from pgarrow.core.extractor cimport PGExtractor
from pgarrow.core.message cimport eof_message
from pgarrow.core.record_batch cimport create_record_batch
from pgarrow.core.schema cimport create_schema


cdef class PGArrow:
    """Convert pgcopy dump to arrow stream."""

    cdef public list columns
    cdef public object pgcopy
    cdef PGExtractor _extractor
    cdef list _oids
    cdef list _nesting
    cdef int _rows_per_batch

    def __init__(
        self,
        columns: list[PGColumn],
        pgcopy: BufferedReader | Path | str,
        rows_per_batch: int = 8192,
    ) -> None:
        """Class initialization."""

        if not any(isinstance(column, PGColumn) for column in columns):
            raise PGArrowValueError(
                "Columns must be list of PGColumn.",
            )

        self.__validate_path(pgcopy)

        if isinstance(pgcopy, Path):
            pgcopy = str(pgcopy)

        self.columns = columns
        self.pgcopy = pgcopy
        self._oids = [column.oid for column in self.columns]
        self._nesting = [column.nested or 0 for column in self.columns]
        self._rows_per_batch = rows_per_batch
        self._extractor = PGExtractor(
            self.pgcopy,
            self._oids,
            self._nesting,
            self._rows_per_batch,
        )

    cpdef void __validate_path(self, object path) except *:
        """Validate path object."""

        if not isinstance(path, (BufferedReader, Path, str)):
            raise PGArrowValueError(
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
    def rows_per_batch(self, rows_value: int):
        self._extractor.set_batch_rows(rows_value)
        self._rows_per_batch

    cpdef void close(self):

        if not self.is_finished:
            self._extractor.close()

    def stream(self) -> Generator[bytearray | memoryview, None, None]:
        """Generate Apache Arrow Stream."""

        if self.is_finished:
            raise PGArrowError("Stream closed.")

        yield create_schema(self.columns)

        while not self.is_finished:
            self._extractor.compile_batch_buffers()
            yield create_record_batch(self._extractor)
            yield self._extractor.build_body()

        yield eof_message()
        self.close()

    cpdef void write(self, object path):
        """Write Arrow Stream to file or fileobj."""

        if hasattr(path, "write"):
            if not path.writable:
                raise PGArrowValueError("Object not in write mode.")
            fileobj = path
        elif isinstance(path, (Path, str)):
            fileobj = open(path, "wb")
        else:
            raise PGArrowValueError("Path must be fileobj or path.")

        for batch in self.stream():
            fileobj.write(batch)
