from libc.stdint cimport int32_t, int64_t

from elephant_hunter.core.pgcodecs.io cimport (
    read_int32,
    read_int64,
    write_int32,
    write_int64,
)
from elephant_hunter.core.nested cimport NestedBufferCollector


cdef void interval_codec(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Convert interval from pgcopy to Arrow MONTH_DAY_NANO."""

    cdef int64_t microseconds = read_int64(pgcopy_buffer)
    cdef int32_t days = read_int32(pgcopy_buffer)
    cdef int32_t months = read_int32(pgcopy_buffer)
    cdef int64_t nanoseconds = microseconds * 1000
    write_int32(arrow_buffer, months)
    write_int32(arrow_buffer, days)
    write_int64(arrow_buffer, nanoseconds)
