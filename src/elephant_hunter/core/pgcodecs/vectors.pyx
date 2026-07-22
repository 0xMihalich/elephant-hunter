from libc.stdint cimport int32_t

from elephant_hunter.core.nested cimport NestedBufferCollector
from elephant_hunter.core.pgcodecs.io cimport read_int32
from elephant_hunter.core.pgcodecs.bytes cimport bytes_codec


cdef void vector_codec(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Convert tsquery from pgcopy to Arrow string."""
    
    cdef int32_t size = read_int32(pgcopy_buffer)
    bytes_codec(pgcopy_buffer, arrow_buffer, size, collector, col_idx)
