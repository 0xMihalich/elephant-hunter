from cython cimport boundscheck, final, wraparound
from cpython.bytes cimport PyBytes_AsString, PyBytes_Check
from libc.stdio cimport fclose, fopen, fread
from libc.stdlib cimport free, realloc
from libc.string cimport memcpy


cdef size_t LOCAL_STEP_SIZE = 512
cdef size_t PYTHON_STEP_SIZE = 65536


@final
cdef class Reader:
    """High-performance data reader.
    Supports local files, pgcopy objects, and file-like objects."""

    def __init__(self, object source):
        """Initialize the data source."""

        self._file = NULL
        self._py_source = None
        self._iterator = None
        self.closed = False
        self.total_read = 0
        self.buffer = NULL
        self.buffer_len = 0
        self.buffer_capacity = 0
        if PyBytes_Check(source):
            self._file = fopen(<const char*>source, "rb")
            if self._file == NULL:
                raise FileNotFoundError(f"File {source} not found.")
            self._mode = MODE_FOPEN
        elif hasattr(source, "__enter__") and not hasattr(source, "read"):
            self._py_source = source
            self._iterator = iter(source.__enter__())
            self._mode = MODE_COPY
        elif hasattr(source, "read"):
            self._py_source = source
            self._mode = MODE_PYTHON_FILE
        else:
            raise BufferError("Unsupported data source type.")

    def __dealloc__(self):
        """Deallocate C memory resources."""

        self.close()

    cdef size_t _ensure_capacity(self, size_t additional_size) except 0:
        """Ensure internal buffer has enough capacity."""

        cdef size_t new_capacity

        if self.buffer_len + additional_size > self.buffer_capacity:
            new_capacity = self.buffer_capacity * 2
            if new_capacity < self.buffer_len + additional_size:
                new_capacity = self.buffer_len + additional_size
            self.buffer = <unsigned char*>realloc(self.buffer, new_capacity)
            if self.buffer == NULL:
                raise MemoryError("Failed to reallocate UniversalReader buffer.")
            self.buffer_capacity = new_capacity
        return self.buffer_capacity

    @boundscheck(False)
    @wraparound(False)
    cdef bint _fetch_next_chunk(self) except False:
        """Fetch next chunk of data from source into internal buffer."""

        cdef object chunk
        cdef unsigned char[:] chunk_view
        cdef size_t chunk_size
        cdef bytes py_data
        cdef const unsigned char* c_bytes_ptr
        cdef size_t nread

        if self._mode == MODE_FOPEN:
            self._ensure_capacity(LOCAL_STEP_SIZE)
            with nogil:
                nread = fread(self.buffer + self.buffer_len, 1, LOCAL_STEP_SIZE, self._file)
                if nread == 0:
                    return False
                self.buffer_len += nread
                return True
        elif self._mode == MODE_COPY:
            try:
                chunk = next(self._iterator)
                chunk_view = chunk
                chunk_size = <size_t>chunk_view.shape[0]
                if chunk_size == 0:
                    return False
                self._ensure_capacity(chunk_size)
                memcpy(self.buffer + self.buffer_len, &chunk_view[0], chunk_size)
                self.buffer_len += chunk_size
                return True
            except StopIteration:
                return False
        elif self._mode == MODE_PYTHON_FILE:
            py_data = self._py_source.read(PYTHON_STEP_SIZE)
            chunk_size = len(py_data)
            if chunk_size == 0:
                return False
            self._ensure_capacity(chunk_size)
            c_bytes_ptr = <const unsigned char*>PyBytes_AsString(py_data)
            memcpy(self.buffer + self.buffer_len, c_bytes_ptr, chunk_size)
            self.buffer_len += chunk_size
            return True
        return False

    @boundscheck(False)
    @wraparound(False)
    cdef size_t read(self, unsigned char* out_ptr, size_t size) nogil:
        """Read data directly into the provided out_ptr in NOGIL mode."""

        cdef size_t bytes_to_copy, bytes_to_header
        cdef bint has_more = True

        if self.closed or size <= 0:
            return 0
        while self.buffer_len < size and has_more:
            with gil:
                has_more = self._fetch_next_chunk()
        if size > self.buffer_len:
            bytes_to_copy = self.buffer_len
        else:
            bytes_to_copy = size
        if bytes_to_copy == 0:
            return 0
        memcpy(out_ptr, self.buffer, bytes_to_copy)
        if bytes_to_copy < self.buffer_len:
            memcpy(self.buffer, self.buffer + bytes_to_copy, self.buffer_len - bytes_to_copy)
        self.buffer_len -= bytes_to_copy
        self.total_read += bytes_to_copy
        return bytes_to_copy

    cdef size_t tell(self) noexcept nogil:
        """Return the current stream position."""

        return self.total_read

    cdef void close(self) noexcept nogil:
        """Close resources and free memory."""

        if not self.closed:
            if self._mode == MODE_FOPEN:
                if self._file != NULL:
                    fclose(self._file)
                    self._file = NULL
            elif self._mode == MODE_COPY:
                with gil:
                    if self._py_source is not None:
                        self._py_source.__exit__(None, None, None)
            self.closed = True
            if self.buffer != NULL:
                free(self.buffer)
                self.buffer = NULL
                self.buffer_capacity = 0
                self.buffer_len = 0
