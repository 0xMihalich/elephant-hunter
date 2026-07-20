cdef size_t VARIABLE_STEP_SIZE

cdef void ensure_buffer_capacity(
    unsigned char** buffer,
    size_t* size,
    size_t* capacity,
    size_t needed,
) noexcept nogil
