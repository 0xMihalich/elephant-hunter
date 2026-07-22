from libc.stdint cimport int32_t

from elephant_hunter.core.nested cimport NestedBufferCollector
from elephant_hunter.core.pgcodecs.bytes cimport bytes_codec


cdef void uuid_codec(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Copy uuid from pgcopy to arrow preserving byte order."""

    bytes_codec(pgcopy_buffer, arrow_buffer, 16, collector, col_idx)
