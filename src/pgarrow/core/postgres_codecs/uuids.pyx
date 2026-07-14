from libc.stdint cimport int32_t

from pgarrow.core.pgcopy.nested cimport NestedBufferCollector
from pgarrow.core.postgres_codecs.chars cimport _bytes


cdef void _uuid(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Copy uuid from pgcopy to arrow preserving byte order."""

    _bytes(pgcopy_buffer, arrow_buffer, 16, collector, col_idx)
