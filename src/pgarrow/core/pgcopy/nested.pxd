cdef struct NestedLevel:
    unsigned char* validity
    unsigned char* offsets
    size_t validity_size
    size_t offsets_size
    size_t null_count


cdef class NestedBufferCollector:
    cdef dict levels

    cdef unsigned char* _allocate_buffer(self)
    cdef void ensure_capacity(
        self,
        unsigned char** buffer,
        size_t* size,
        size_t* capacity,
        size_t needed,
    ) noexcept nogil
    cdef void add_level(self, int col_idx)
