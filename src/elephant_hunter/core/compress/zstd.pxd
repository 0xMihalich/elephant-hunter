cdef class ZSTDCompressor:
    cdef:
        object context
        object _out_buffer
        object _out_buf_struct
        object _in_buf_struct
        object _null
        short _level
        size_t _out_capacity

    cdef void _reset_in_buffer(self, memoryview data)
    cdef memoryview _compress_chunk(self, int operation)
    cdef memoryview _compress_empty(self)
    cdef void _cleanup(self)
