from libc.stdio cimport FILE


cdef enum ReaderMode:
    MODE_FOPEN = 1
    MODE_COPY = 2
    MODE_PYTHON_FILE = 3


cdef class Reader:
    cdef FILE* _file
    cdef object _py_source
    cdef object _copy
    cdef ReaderMode _mode
    cdef bint closed
    cdef size_t total_read
    cdef unsigned char* buffer
    cdef size_t buffer_len
    cdef size_t buffer_capacity

    cdef size_t _ensure_capacity(self, size_t additional_size) noexcept nogil
    cdef bint _fetch_next_chunk(self) except False
    cdef size_t read(self, unsigned char* out_ptr, size_t size) noexcept nogil
    cdef size_t tell(self) noexcept nogil
    cdef void close(self) noexcept nogil
