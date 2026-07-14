from libc.stdint cimport int32_t

from pgarrow.core.pgcopy.nested cimport NestedBufferCollector
from pgarrow.core.pgcopy.io_numbers cimport read_int32
from pgarrow.core.postgres_codecs.chars cimport _bytes


cdef void _vector(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Convert tsquery from pgcopy to Arrow string."""
    
    cdef int32_t size = read_int32(pgcopy_buffer)
    _bytes(pgcopy_buffer, arrow_buffer, size, collector, col_idx)
