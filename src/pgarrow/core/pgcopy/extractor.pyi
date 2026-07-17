from io import BufferedReader


class PGExtractor:
    finished: bool
    columns: int
    rows_per_batch: int
    batch_body_length: int
    rows: int
    batch_rows: int
    oids: list[int]
    type_sizes: list[int]
    sizes: list[int]
    offsets: list[int]
    null_counts: list[int]

    def __init__(
        self,
        path: str | BufferedReader,
        oids: list[int],
        nesting: list[int],
        rows_per_batch: int = 8192,
    ) -> None: ...
    def __dealloc__(self) -> None: ...
    def compile_batch_buffers(self) -> None: ...
    def set_batch_rows(self, rows_per_batch: int) -> None: ...
    def close(self) -> None: ...
    def build_body(self) -> memoryview: ...
