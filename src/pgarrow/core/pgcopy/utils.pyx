from libc.stdint cimport int32_t
from libc.stdlib cimport realloc


cdef size_t VARIABLE_STEP_SIZE = 4096


cdef inline void ensure_buffer_capacity(
    unsigned char** buffer,
    size_t* size,
    size_t* capacity,
    size_t needed,
) noexcept nogil:
    """Reallocate buffer with new capacity."""

    if size[0] + needed <= capacity[0]:
        return

    cdef size_t new_cap
    cdef unsigned char* new_buf
    new_cap = capacity[0] + VARIABLE_STEP_SIZE
    new_buf = <unsigned char*>realloc(buffer[0], new_cap)
    buffer[0] = new_buf
    capacity[0] = new_cap


cdef inline int32_t set_validity_bit(
    unsigned char* validity_buffer,
    size_t* null_count,
    int32_t length,
    int row_idx,
) noexcept nogil:
    """Set validity bit for a value."""

    if length == -1:
        validity_buffer[row_idx // 8] &= ~(1 << (row_idx % 8))
        null_count[0] += 1
        return 0

    validity_buffer[row_idx // 8] |= (1 << (row_idx % 8))
    return length
