from libc.stdint cimport int32_t


cdef size_t VARIABLE_STEP_SIZE
cdef void ensure_buffer_capacity(
    unsigned char** buffer,
    size_t* size,
    size_t* capacity,
    size_t needed,
) noexcept nogil
cdef int32_t set_validity_bit(
    unsigned char* validity_buffer,
    size_t* null_count,
    int32_t length,
    int row_idx,
) noexcept nogil
