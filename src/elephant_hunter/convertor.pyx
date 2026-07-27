from collections.abc import Generator
from io import BufferedReader
from pathlib import Path
from types import TracebackType

from elephant_hunter.column import PGColumn
from elephant_hunter.errors import ElephantHunterError, ElephantHunterValueError

from elephant_hunter.core.extractor cimport PGExtractor
from elephant_hunter.core.compress.zstd cimport ZSTDCompressor
from elephant_hunter.core.message cimport eof_message
from elephant_hunter.core.record_batch cimport create_record_batch
from elephant_hunter.core.schema cimport create_schema


cdef class ElephantHunter:
    """Convert pgcopy dump to arrow stream."""

    cdef:
        public list columns
        public object pgcopy
        PGExtractor _extractor
        ZSTDCompressor _zstd
        list _oids
        list _nesting
        int _rows_per_batch
        size_t _total_bytes
        size_t _compressed_bytes

    def __init__(
        self,
        columns: list[PGColumn],
        pgcopy: BufferedReader | Path | str,
        rows_per_batch: int = 8192,
        zstd_level: int = 3,
    ) -> None:
        """Class initialization."""

        if not any(isinstance(column, PGColumn) for column in columns):
            raise ElephantHunterValueError(
                "Columns must be list of PGColumn.",
            )

        if isinstance(pgcopy, Path):
            pgcopy = str(pgcopy)

        self.columns = columns
        self.pgcopy = pgcopy
        self._oids = [column.oid for column in self.columns]
        self._nesting = [column.nested for column in self.columns]
        self._rows_per_batch = rows_per_batch
        self._total_bytes = 0
        self._compressed_bytes = 0
        self._extractor = PGExtractor(
            self.pgcopy,
            self._oids,
            self._nesting,
            self._rows_per_batch,
        )
        self._zstd = ZSTDCompressor(zstd_level)

    def __enter__(self) -> "ElephantHunter":
        return self

    def __exit__(
        self,
        exc_type: type[BaseException] | None,
        exc_val: BaseException | None,
        exc_tb: TracebackType | None,
    ) -> None:
        _ = exc_type, exc_val, exc_tb
        self.close()

    def __repr__(self) -> str:
        cdef str object_info = str(self.pgcopy).strip("<> ")
        cdef str compressed_size = ""

        if self._compressed_bytes:
            compressed_size = f"\nCompressed Size: {self.compressed_size}"

        return f"""ElephantHunter>
Data Source: <{object_info}>
Columns: {self.num_columns:,}
Rows: {self.total_rows:,}
Record Batches: {self.total_batches:,}
Rows per Batch: {self.rows_per_batch:,}
Arrow Stream Size: {self.total_size}{compressed_size}"""

    cdef memoryview __calc_size(self, memoryview chunk):
        """Calc total_bytes."""

        self._total_bytes += chunk.nbytes
        return chunk

    cdef memoryview __calc_compressed_size(self, memoryview chunk):
        """Calc total_bytes."""

        self._compressed_bytes += chunk.nbytes
        return chunk

    cdef str __string_size(self, size_t size):
        """Convert byte size to a human-readable string."""

        cdef str unit, value

        if size <= 0:
            return "0 B"

        for unit in ("B", "KB", "MB", "GB", "TB", "PB", "EB", "ZB", "YB"):

            if size < 1024 or unit == "YB":

                if unit == "B":
                    return f"{size} B"

                value = f"{size:.2f}".rstrip("0.")
                return f"{value} {unit}"

            size /= 1024

    @property
    def num_columns(self) -> int:
        return self._extractor.columns

    @property
    def total_rows(self) -> int:
        return self._extractor.rows

    @property
    def total_batches(self) -> int:
        return self._extractor.batch_count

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

    @property
    def total_size(self) -> str:
        cdef size_t bytes_per_row = self._total_bytes / self.total_rows if self.total_rows > 0 else 0
        cdef str string_size = self.__string_size(self._total_bytes)
        return f"{string_size} ({self._total_bytes:,} bytes, ~{bytes_per_row:.2f} bytes/row)"


    @property
    def compressed_size(self) -> str:
        cdef str string_size = self.__string_size(self._compressed_bytes)
        return f"{string_size} ({self._compressed_bytes:,} bytes)"

    cpdef void close(self):

        if not self.is_finished:
            self._extractor.close()

    def stream(self) -> Generator[memoryview, None, None]:
        """Generate Apache Arrow Stream."""

        if self.is_finished:
            raise ElephantHunterError("Stream closed.")

        yield self.__calc_size(create_schema(self.columns))

        while not self.is_finished:
            self._extractor.compile_batch_buffers()
            yield self.__calc_size(create_record_batch(self._extractor))
            yield self.__calc_size(self._extractor.build_body())

        yield self.__calc_size(eof_message())
        self.close()

    def zstd_stream(self) -> Generator[memoryview, None, None]:
        """Generate zstd compressed Apache Arrow Stream."""

        for chunk in self._zstd.send_chunks(self.stream()):
            yield self.__calc_compressed_size(chunk)

    cpdef void write(self, object path, bint compressed = False):
        """Write Arrow Stream to file or fileobj."""

        cdef object generator

        if hasattr(path, "write"):
            if not path.writable:
                raise ElephantHunterValueError("Object not in write mode.")
            fileobj = path
        elif isinstance(path, (Path, str)):
            fileobj = open(path, "wb")
        else:
            raise ElephantHunterValueError("Path must be fileobj or path.")

        if compressed:
            generator = self.zstd_stream()
        else:
            generator = self.stream()

        for batch in generator:
            fileobj.write(batch)
