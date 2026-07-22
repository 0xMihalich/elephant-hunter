from libc.stdint cimport int32_t, uint8_t, uint32_t
from libc.stdlib cimport malloc, free
from libc.string cimport memcpy

from elephant_hunter.core.pgcodecs.io cimport read_uint8
from elephant_hunter.core.nested cimport NestedBufferCollector


cdef void bytes_codec(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Copy bytes from pgcopy to arrow."""

    memcpy(arrow_buffer[0], pgcopy_buffer[0], length)
    pgcopy_buffer[0] += length
    arrow_buffer[0] += length


cdef void varbit_codec(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Convert varbit from pgcopy to Arrow string."""

    cdef uint32_t bit_length = (<uint32_t>pgcopy_buffer[0][0] << 24) | \
                               (<uint32_t>pgcopy_buffer[0][1] << 16) | \
                               (<uint32_t>pgcopy_buffer[0][2] << 8) | \
                               pgcopy_buffer[0][3]
    cdef int byte_length = (bit_length + 7) // 8
    cdef char* buf = <char*>malloc(bit_length + 1)
    cdef int i, j, bits_left, bits_to_read, pos = 0
    cdef uint8_t byte_val
    pgcopy_buffer[0] += 4

    for i in range(byte_length):
        byte_val = read_uint8(pgcopy_buffer)
        bits_left = bit_length - i * 8

        if bits_left <= 0:
            break

        if bits_left >= 8:
            bits_to_read = 8
        else:
            bits_to_read = bits_left

        for j in range(7, 7 - bits_to_read, -1):
            if (byte_val >> j) & 1:
                buf[pos] = 49
            else:
                buf[pos] = 48

            pos += 1

    memcpy(arrow_buffer[0], buf, pos)
    arrow_buffer[0] += pos
    free(buf)
