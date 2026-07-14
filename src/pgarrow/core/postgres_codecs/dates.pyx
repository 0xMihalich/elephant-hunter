from libc.stdint cimport int32_t

from pgarrow.core.pgcopy.io_numbers cimport read_int32, write_int32
from pgarrow.core.pgcopy.nested cimport NestedBufferCollector


cdef int32_t DATE_EPOCH_OFFSET = 10957


cdef void _date(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Convert date bytes pgcopy into date bytes arrow."""

    cdef int32_t pg_date = read_int32(pgcopy_buffer)
    cdef int32_t arrow_date = pg_date + DATE_EPOCH_OFFSET
    write_int32(arrow_buffer, arrow_date)
