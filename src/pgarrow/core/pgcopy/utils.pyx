from libc.stdlib cimport realloc


cdef size_t VARIABLE_STEP_SIZE = 4096


cdef inline void ensure_buffer_capacity(
    unsigned char** buffer,
    size_t* size,
    size_t* capacity,
    size_t needed,
) noexcept nogil:

    if size[0] + needed <= capacity[0]:
        return

    cdef size_t new_cap
    cdef unsigned char* new_buf
    new_cap = capacity[0] + VARIABLE_STEP_SIZE
    new_buf = <unsigned char*>realloc(buffer[0], new_cap)
    buffer[0] = new_buf
    capacity[0] = new_cap
