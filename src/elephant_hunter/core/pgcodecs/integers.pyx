from libc.stdint cimport int16_t, int32_t, int64_t, uint32_t
from elephant_hunter.core.pgcodecs.io cimport (
    read_int16,
    read_int32,
    read_int64,
    read_uint32,
    write_int16,
    write_int32,
    write_int64,
    write_uint32,
)
from elephant_hunter.core.nested cimport NestedBufferCollector


cdef void int16_codec(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Convert int16 from pgcopy (big-endian) to arrow (little-endian)."""

    cdef int16_t value = read_int16(pgcopy_buffer)
    write_int16(arrow_buffer, value)


cdef void int32_codec(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Convert int32 from pgcopy (big-endian) to arrow (little-endian)."""

    cdef int32_t value = read_int32(pgcopy_buffer)
    write_int32(arrow_buffer, value)


cdef void int64_codec(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Convert int64 from pgcopy (big-endian) to arrow (little-endian)."""

    cdef int64_t value = read_int64(pgcopy_buffer)
    write_int64(arrow_buffer, value)


cdef void uint32_codec(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Convert uint32 from pgcopy (big-endian) to arrow (little-endian)."""

    cdef uint32_t value = read_uint32(pgcopy_buffer)
    write_uint32(arrow_buffer, value)
