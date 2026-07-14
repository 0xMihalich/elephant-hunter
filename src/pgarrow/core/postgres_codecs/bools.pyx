from libc.stdint cimport int32_t

from pgarrow.core.pgcopy.nested cimport NestedBufferCollector


cdef void _bool(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Copy bool from pgcopy to arrow."""
    
    arrow_buffer[0][0] = pgcopy_buffer[0][0]
    pgcopy_buffer[0] += 1
    arrow_buffer[0] += 1
