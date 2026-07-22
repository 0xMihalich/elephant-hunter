from libc.stdint cimport int32_t, int64_t

from elephant_hunter.core.pgcodecs.io cimport read_int64, write_int64
from elephant_hunter.core.nested cimport NestedBufferCollector


cdef void time_codec(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Convert time bytes pgcopy into time bytes arrow."""

    cdef int64_t time = read_int64(pgcopy_buffer)
    write_int64(arrow_buffer, time)


cdef void timetz_codec(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Convert timetz bytes pgcopy into time bytes arrow."""

    time_codec(pgcopy_buffer, arrow_buffer, 0, collector, col_idx)
    pgcopy_buffer[0] += 4
