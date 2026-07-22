from libc.stdint cimport int32_t, uint8_t, uint16_t
from libc.stdio cimport sprintf
from libc.string cimport memcpy

from elephant_hunter.core.pgcodecs.io cimport read_uint8
from elephant_hunter.core.nested cimport NestedBufferCollector


cdef void ipaddr_codec(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Convert inet/cidr from pgcopy to Arrow string."""

    cdef uint8_t ip_family = read_uint8(pgcopy_buffer)
    cdef uint8_t ip_netmask = read_uint8(pgcopy_buffer)
    cdef uint8_t is_cidr = read_uint8(pgcopy_buffer)
    cdef uint8_t ip_length = read_uint8(pgcopy_buffer)
    cdef char[64] buf
    cdef int pos = 0
    cdef int section
    cdef uint8_t octet
    cdef uint16_t group

    if ip_family == 2:
        for section in range(ip_length):
            octet = read_uint8(pgcopy_buffer)
            pos += sprintf(buf + pos, "%d", octet)

            if section < ip_length - 1:
                buf[pos] = 46
                pos += 1
    else:
        for section in range(ip_length // 2):
            group = (<uint16_t>pgcopy_buffer[0][0] << 8) | pgcopy_buffer[0][1]
            pgcopy_buffer[0] += 2
            pos += sprintf(buf + pos, "%04x", group)

            if section < ip_length // 2 - 1:
                buf[pos] = 58
                pos += 1

    if is_cidr:
        pos += sprintf(buf + pos, "/%d", ip_netmask)

    memcpy(arrow_buffer[0], buf, pos)
    arrow_buffer[0] += pos


cdef void macaddr_codec(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Convert macaddr (6 bytes) from pgcopy to Arrow string."""

    cdef char[18] buf
    cdef int pos = 0
    cdef int section
    cdef uint8_t byte

    for section in range(6):
        byte = read_uint8(pgcopy_buffer)
        pos += sprintf(buf + pos, "%02x", byte)

        if section < 5:
            buf[pos] = 58
            pos += 1

    memcpy(arrow_buffer[0], buf, pos)
    arrow_buffer[0] += pos


cdef void macaddr8_codec(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Convert macaddr8 (8 bytes) from pgcopy to Arrow string."""

    cdef char[24] buf
    cdef int pos = 0
    cdef int section
    cdef uint8_t byte

    for section in range(8):
        byte = read_uint8(pgcopy_buffer)
        pos += sprintf(buf + pos, "%02x", byte)

        if section < 7:
            buf[pos] = 58
            pos += 1

    memcpy(arrow_buffer[0], buf, pos)
    arrow_buffer[0] += pos
