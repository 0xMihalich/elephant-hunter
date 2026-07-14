
from libc.stdint cimport (
    int16_t,
    int32_t,
    int64_t,
    uint8_t,
    uint32_t,
    uint64_t,
)
from libc.string cimport memcpy


cdef double read_double(const unsigned char** pgcopy_buffer) noexcept nogil:
    """Read double from pgcopy buffer and move cursor (big-endian)."""

    cdef double value
    cdef uint64_t bits = (<uint64_t>pgcopy_buffer[0][0] << 56) | \
                         (<uint64_t>pgcopy_buffer[0][1] << 48) | \
                         (<uint64_t>pgcopy_buffer[0][2] << 40) | \
                         (<uint64_t>pgcopy_buffer[0][3] << 32) | \
                         (<uint64_t>pgcopy_buffer[0][4] << 24) | \
                         (<uint64_t>pgcopy_buffer[0][5] << 16) | \
                         (<uint64_t>pgcopy_buffer[0][6] << 8) | \
                         pgcopy_buffer[0][7]
    pgcopy_buffer[0] += 8
    memcpy(&value, &bits, 8)
    return value


cdef float read_float(const unsigned char** pgcopy_buffer) noexcept nogil:
    """Read float from pgcopy (big-endian) and move cursor."""

    cdef float value
    cdef uint32_t bits = (<uint32_t>pgcopy_buffer[0][0] << 24) | \
                         (<uint32_t>pgcopy_buffer[0][1] << 16) | \
                         (<uint32_t>pgcopy_buffer[0][2] << 8) | \
                         pgcopy_buffer[0][3]
    pgcopy_buffer[0] += 4
    memcpy(&value, &bits, 4)
    return value


cdef int16_t read_int16(const unsigned char** pgcopy_buffer) noexcept nogil:
    """Unpack int16_t from pgcopy bytes and move cursor (big-endian)."""

    cdef const unsigned char* data = pgcopy_buffer[0]
    cdef int16_t value = (<int16_t>data[0] << 8) | data[1]
    pgcopy_buffer[0] += 2
    return value


cdef int32_t read_int32(const unsigned char** pgcopy_buffer) noexcept nogil:
    """Unpack int32_t from pgcopy bytes and move cursor (big-endian)."""

    cdef const unsigned char* data = pgcopy_buffer[0]
    cdef int32_t value = (<int32_t>data[0] << 24) | \
                         (<int32_t>data[1] << 16) | \
                         (<int32_t>data[2] << 8) | \
                         data[3]
    pgcopy_buffer[0] += 4
    return value


cdef int64_t read_int64(const unsigned char** pgcopy_buffer) noexcept nogil:
    """Unpack int64_t from pgcopy bytes and move cursor (big-endian)."""

    cdef const unsigned char* data = pgcopy_buffer[0]
    cdef int64_t value = (<int64_t>data[0] << 56) | \
                         (<int64_t>data[1] << 48) | \
                         (<int64_t>data[2] << 40) | \
                         (<int64_t>data[3] << 32) | \
                         (<int64_t>data[4] << 24) | \
                         (<int64_t>data[5] << 16) | \
                         (<int64_t>data[6] << 8) | \
                         data[7]
    pgcopy_buffer[0] += 8
    return value


cdef uint8_t read_uint8(const unsigned char** pgcopy_buffer) noexcept nogil:
    """Read one byte from pgcopy buffer and move cursor (big-endian)."""

    cdef uint8_t value = pgcopy_buffer[0][0]
    pgcopy_buffer[0] += 1
    return value


cdef uint32_t read_uint32(const unsigned char** pgcopy_buffer) noexcept nogil:
    """Unpack uint32_t from pgcopy bytes and move cursor (big-endian)."""

    cdef const unsigned char* data = pgcopy_buffer[0]
    cdef uint32_t value = (<uint32_t>data[0] << 24) | \
                          (<uint32_t>data[1] << 16) | \
                          (<uint32_t>data[2] << 8) | \
                          data[3]
    pgcopy_buffer[0] += 4
    return value


cdef void write_int16(
    unsigned char** arrow_buffer,
    int16_t value,
) noexcept nogil:
    """Pack int16_t into arrow bytes and move cursor (little-endian)."""

    cdef unsigned char* buf = arrow_buffer[0]
    buf[0] = <unsigned char>(value & 0xff)
    buf[1] = <unsigned char>((value >> 8) & 0xff)
    arrow_buffer[0] += 4


cdef void write_int32(
    unsigned char** arrow_buffer,
    int32_t value,
) noexcept nogil:
    """Pack int32_t into arrow bytes and move cursor (little-endian)."""

    cdef unsigned char* buf = arrow_buffer[0]
    buf[0] = <unsigned char>(value & 0xff)
    buf[1] = <unsigned char>((value >> 8) & 0xff)
    buf[2] = <unsigned char>((value >> 16) & 0xff)
    buf[3] = <unsigned char>((value >> 24) & 0xff)
    arrow_buffer[0] += 4


cdef void write_int64(
    unsigned char** arrow_buffer,
    int64_t value,
) noexcept nogil:
    """Pack int64_t into arrow bytes and move cursor (little-endian)."""

    cdef unsigned char* buf = arrow_buffer[0]
    buf[0] = <unsigned char>(value & 0xff)
    buf[1] = <unsigned char>((value >> 8) & 0xff)
    buf[2] = <unsigned char>((value >> 16) & 0xff)
    buf[3] = <unsigned char>((value >> 24) & 0xff)
    buf[4] = <unsigned char>((value >> 32) & 0xff)
    buf[5] = <unsigned char>((value >> 40) & 0xff)
    buf[6] = <unsigned char>((value >> 48) & 0xff)
    buf[7] = <unsigned char>((value >> 56) & 0xff)
    arrow_buffer[0] += 8


cdef void write_uint32(
    unsigned char** arrow_buffer,
    uint32_t value,
) noexcept nogil:
    """Pack uint32_t into arrow bytes and move cursor (little-endian)."""

    cdef unsigned char* buf = arrow_buffer[0]
    buf[0] = <unsigned char>(value & 0xff)
    buf[1] = <unsigned char>((value >> 8) & 0xff)
    buf[2] = <unsigned char>((value >> 16) & 0xff)
    buf[3] = <unsigned char>((value >> 24) & 0xff)
    arrow_buffer[0] += 4
