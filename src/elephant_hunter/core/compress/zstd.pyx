from zstandard._cffi import ffi, lib


cdef class ZSTDCompressor:

    def __init__(self, compression_level: int = 3) -> None:
        self.context = lib.ZSTD_createCCtx()
        self._null = ffi.NULL

        if self.context == self._null:
            raise MemoryError("Failed to create ZSTD context")

        self._level = <short>compression_level
        self._out_capacity = lib.ZSTD_CStreamOutSize()
        self._out_buffer = ffi.new("char[]", self._out_capacity)
        self._out_buf_struct = ffi.new("ZSTD_outBuffer *", {
            "dst": self._out_buffer,
            "size": self._out_capacity,
            "pos": 0
        })
        self._in_buf_struct = ffi.new("ZSTD_inBuffer *", {
            "src": self._null,
            "size": 0,
            "pos": 0
        })
        lib.ZSTD_CCtx_setParameter(
            self.context,
            lib.ZSTD_c_compressionLevel,
            compression_level
        )

    cdef inline void _reset_in_buffer(self, memoryview data):
        """Setup input buffer from any buffer-protocol object."""

        self._in_buf_struct.src = ffi.from_buffer(data)
        self._in_buf_struct.size = len(data)
        self._in_buf_struct.pos = 0

    cdef inline memoryview _compress_chunk(self, int operation):
        """Compress current input chunk, return memoryview of output."""

        cdef object remaining

        self._out_buf_struct.pos = 0
        remaining = lib.ZSTD_compressStream2(
            self.context,
            self._out_buf_struct,
            self._in_buf_struct,
            operation,
        )

        if lib.ZSTD_isError(remaining):
            raise ValueError(f"ZSTD error: {ffi.string(lib.ZSTD_getErrorName(remaining))}")

        if self._out_buf_struct.pos > 0:
            return memoryview(ffi.buffer(self._out_buffer, self._out_buf_struct.pos))

    def send_chunks(self, object bytes_data) -> memoryview:
        cdef object iterator = iter(bytes_data)
        cdef size_t count_chunk = 0
        cdef memoryview chunk
        cdef memoryview compressed

        for chunk in iterator:
            count_chunk += 1
            self._reset_in_buffer(chunk)
            while self._in_buf_struct.pos < self._in_buf_struct.size:
                compressed = self._compress_chunk(lib.ZSTD_e_continue)

                if compressed is not None:
                    yield compressed

        if count_chunk == 0:
            yield self._compress_empty()
        else:
            self._in_buf_struct.src = self._null
            self._in_buf_struct.size = 0
            self._in_buf_struct.pos = 0

            while True:
                yield self._compress_chunk(lib.ZSTD_e_end)
                self._out_buf_struct.pos = 0
                remaining = lib.ZSTD_compressStream2(
                    self.context,
                    self._out_buf_struct,
                    self._in_buf_struct,
                    lib.ZSTD_e_end,
                )

                if remaining == 0:
                    break

                if self._out_buf_struct.pos > 0:
                    yield memoryview(ffi.buffer(self._out_buffer, self._out_buf_struct.pos))
                    self._out_buf_struct.pos = 0

        self._cleanup()

    cdef inline memoryview _compress_empty(self):
        """Compress empty data."""

        cdef size_t size = lib.ZSTD_compressBound(0)
        cdef object out_buf = ffi.new("char[]", size)
        cdef size_t compressed_size = lib.ZSTD_compress(out_buf, size, self._null, 0, self._level)

        if lib.ZSTD_isError(compressed_size):
            raise ValueError(f"Empty compression error: {ffi.string(lib.ZSTD_getErrorName(compressed_size))}")

        return memoryview(ffi.buffer(out_buf, compressed_size))

    cdef inline void _cleanup(self):
        """Clean up resources."""

        if self.context != self._null:
            lib.ZSTD_freeCCtx(self.context)
            self.context = self._null

    def __dealloc__(self):
        self._cleanup()
