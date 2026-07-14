from libc.stdio cimport FILE


cdef class Reader:
    cdef:
        FILE* _file
        object _py_source
        bint _use_python_read
        bint _closed
        bytes _buffer
        readonly size_t read_count
    cdef size_t _read_from_file(self, unsigned char** buffer, size_t size)
    cdef size_t _read_from_python(self, unsigned char** buffer, size_t size)
    cdef size_t read_bytes(self, unsigned char** buffer, size_t size) except *
    cpdef memoryview read(self, size_t size)
    cpdef void close(self)
