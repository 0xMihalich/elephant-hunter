from libc.stdint cimport int32_t, int64_t, uint32_t, uint64_t
from libc.string cimport memcpy

from pgarrow.core.pgcopy.io_numbers cimport (
    read_float,
    read_double,
    write_int32,
    write_int64,
)
from pgarrow.core.pgcopy.nested cimport NestedBufferCollector


cdef void _float32(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Convert float32 from pgcopy (big-endian) to arrow (little-endian)."""

    cdef uint32_t bits
    cdef float value = read_float(pgcopy_buffer)
    pgcopy_buffer[0] += 4
    memcpy(&bits, &value, 4)
    write_int32(arrow_buffer, <int32_t>bits)


cdef void _float64(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Convert float64 from pgcopy (big-endian) to arrow (little-endian)."""

    cdef uint64_t bits
    cdef double value = read_double(pgcopy_buffer)
    pgcopy_buffer[0] += 8
    memcpy(&bits, &value, 8)
    write_int64(arrow_buffer, <int64_t>bits)
