from libc.stdint cimport int32_t, int64_t, uint32_t, uint64_t
from libc.string cimport memcpy

from elephant_hunter.core.pgcodecs.io cimport (
    read_float,
    read_double,
    write_int32,
    write_int64,
)
from elephant_hunter.core.nested cimport NestedBufferCollector


cdef void float32_codec(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Convert float32 from pgcopy (big-endian) to arrow (little-endian)."""

    cdef uint32_t bits
    cdef float value = read_float(pgcopy_buffer)
    memcpy(&bits, &value, 4)
    write_int32(arrow_buffer, <int32_t>bits)


cdef void float64_codec(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Convert float64 from pgcopy (big-endian) to arrow (little-endian)."""

    cdef uint64_t bits
    cdef double value = read_double(pgcopy_buffer)
    memcpy(&bits, &value, 8)
    write_int64(arrow_buffer, <int64_t>bits)
