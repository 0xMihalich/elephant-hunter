from libc.stdint cimport int32_t

from pgarrow.core.nested cimport NestedBufferCollector
from pgarrow.core.pgcodecs.bytes cimport bytes_codec


cdef void uuid_codec(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Copy uuid from pgcopy to arrow preserving byte order."""

    bytes_codec(pgcopy_buffer, arrow_buffer, 16, collector, col_idx)
