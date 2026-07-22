from libc.stdint cimport int32_t, int64_t

from elephant_hunter.core.pgcodecs.io cimport read_int64, write_int64
from elephant_hunter.core.nested cimport NestedBufferCollector


cdef int64_t TIMESTAMP_EPOCH_OFFSET = 946684800000000


cdef void timestamp_codec(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Convert timestamp bytes pgcopy into timestamp bytes arrow."""

    cdef int64_t pg_ts = read_int64(pgcopy_buffer)
    cdef int64_t arrow_ts = pg_ts + TIMESTAMP_EPOCH_OFFSET
    write_int64(arrow_buffer, arrow_ts)
