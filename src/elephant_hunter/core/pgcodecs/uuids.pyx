from libc.stdint cimport int32_t

from elephant_hunter.core.nested cimport NestedBufferCollector
from elephant_hunter.core.pgcodecs.bytes cimport bytes_codec


DEF HEX_STRING = "0123456789abcdef"


cdef inline void _write_hex_byte(
    unsigned char byte,
    unsigned char** dst,
) noexcept nogil:
    """Write 2 hex characters for a single byte."""

    dst[0][0] = HEX_STRING[(byte >> 4) & 0x0f]
    dst[0][1] = HEX_STRING[byte & 0x0f]
    dst[0] += 2


cdef inline void _write_hyphen(
    unsigned char** dst,
) noexcept nogil:
    """Write a hyphen."""

    dst[0][0] = 45
    dst[0] += 1


cdef inline void _write_uuid_part(
    unsigned char** src,
    unsigned char** dst,
    int size,
    bint add_hyphen,
) noexcept nogil:
    """Write a part of UUID: size bytes -> size*2 hex chars."""

    cdef int i

    for i in range(size):
        _write_hex_byte(src[0][0], dst)
        src[0] += 1

    if add_hyphen:
        _write_hyphen(dst)


cdef void uuid_string_codec(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Convert UUID to string xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx."""

    cdef unsigned char* src = pgcopy_buffer[0]
    cdef unsigned char* dst = arrow_buffer[0]
    _write_uuid_part(&src, &dst, 4, True)
    _write_uuid_part(&src, &dst, 2, True)
    _write_uuid_part(&src, &dst, 2, True)
    _write_uuid_part(&src, &dst, 2, True)
    _write_uuid_part(&src, &dst, 6, False)
    pgcopy_buffer[0] = src
    arrow_buffer[0] = dst


cdef void uuid_codec(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Copy uuid from pgcopy to arrow preserving byte order."""

    bytes_codec(pgcopy_buffer, arrow_buffer, 16, collector, col_idx)
