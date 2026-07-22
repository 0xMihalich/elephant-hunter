from libc.stdint cimport (
    int8_t,
    int16_t,
    int32_t,
    int64_t,
    uint8_t,
    uint16_t,
    uint32_t,
    uint64_t,
)
from libc.string cimport memcpy


cdef bint read_bool(
    const unsigned char* buf,
    uint32_t head,
) noexcept nogil:
    """Unpack boolean value from buffer at offset."""

    return <bint>(buf[head])


cdef int8_t read_int8(
    const unsigned char* buf,
    uint32_t head,
) noexcept nogil:
    """Unpack int8 value from buffer at offset."""

    return <int8_t>buf[head]


cdef int16_t read_int16(
    const unsigned char* buf,
    uint32_t head,
) noexcept nogil:
    """Unpack int16 value from buffer at offset."""

    return (<int16_t>buf[head]) | \
           (<int16_t>buf[head + 1] << 8)


cdef int32_t read_int32(
    const unsigned char* buf,
    uint32_t head,
) noexcept nogil:
    """Unpack int32 value from buffer at offset."""

    return (<int32_t>buf[head]) | \
           (<int32_t>buf[head + 1] << 8) | \
           (<int32_t>buf[head + 2] << 16) | \
           (<int32_t>buf[head + 3] << 24)


cdef int64_t read_int64(
    const unsigned char* buf,
    uint32_t head,
) noexcept nogil:
    """Unpack int64 value from buffer at offset."""

    return (<int64_t>buf[head]) | \
           (<int64_t>buf[head + 1] << 8) | \
           (<int64_t>buf[head + 2] << 16) | \
           (<int64_t>buf[head + 3] << 24) | \
           (<int64_t>buf[head + 4] << 32) | \
           (<int64_t>buf[head + 5] << 40) | \
           (<int64_t>buf[head + 6] << 48) | \
           (<int64_t>buf[head + 7] << 56)


cdef uint8_t read_uint8(
    const unsigned char* buf,
    uint32_t head,
) noexcept nogil:
    """Unpack uint8 value from buffer at offset."""

    return <uint8_t>buf[head]


cdef uint16_t read_uint16(
    const unsigned char* buf,
    uint32_t head,
) noexcept nogil:
    """Unpack uint16 value from buffer at offset."""

    return (<uint16_t>buf[head]) | \
           (<uint16_t>buf[head + 1] << 8)


cdef uint32_t read_uint32(
    const unsigned char* buf,
    uint32_t head,
) noexcept nogil:
    """Unpack uint32 value from buffer at offset."""

    return (<uint32_t>buf[head]) | \
           (<uint32_t>buf[head + 1] << 8) | \
           (<uint32_t>buf[head + 2] << 16) | \
           (<uint32_t>buf[head + 3] << 24)


cdef uint64_t read_uint64(
    const unsigned char* buf,
    uint32_t head,
) noexcept nogil:
    """Unpack uint64 value from buffer at offset."""

    return (<uint64_t>buf[head]) | \
           (<uint64_t>buf[head + 1] << 8) | \
           (<uint64_t>buf[head + 2] << 16) | \
           (<uint64_t>buf[head + 3] << 24) | \
           (<uint64_t>buf[head + 4] << 32) | \
           (<uint64_t>buf[head + 5] << 40) | \
           (<uint64_t>buf[head + 6] << 48) | \
           (<uint64_t>buf[head + 7] << 56)


cdef float read_float32(
    const unsigned char* buf,
    uint32_t head,
) noexcept nogil:
    """Unpack float value from buffer at offset."""

    cdef uint32_t bits = read_uint32(buf, head)
    cdef float value
    memcpy(&value, &bits, 4)
    return value


cdef double read_float64(
    const unsigned char* buf,
    uint32_t head,
) noexcept nogil:
    """Unpack double value from buffer at offset."""

    cdef uint64_t bits = read_uint64(buf, head)
    cdef double value
    memcpy(&value, &bits, 8)
    return value


cdef void write_bool(
    unsigned char* buf,
    uint32_t head,
    bint value,
) noexcept nogil:
    """Pack boolean value into buffer at offset."""

    buf[head] = value


cdef void write_int8(
    unsigned char* buf,
    uint32_t head,
    int8_t value,
) noexcept nogil:
    """Pack int8 value into buffer at offset."""

    buf[head] = <unsigned char>value


cdef void write_int16(
    unsigned char* buf,
    uint32_t head,
    int16_t value,
) noexcept nogil:
    """Pack int16 value into buffer at offset."""

    buf[head] = <unsigned char>(value & 0xff)
    buf[head + 1] = <unsigned char>((value >> 8) & 0xff)


cdef void write_int32(
    unsigned char* buf,
    uint32_t head,
    int32_t value,
) noexcept nogil:
    """Pack int32 value into buffer at offset."""

    buf[head] = <unsigned char>(value & 0xff)
    buf[head + 1] = <unsigned char>((value >> 8) & 0xff)
    buf[head + 2] = <unsigned char>((value >> 16) & 0xff)
    buf[head + 3] = <unsigned char>((value >> 24) & 0xff)


cdef void write_int64(
    unsigned char* buf,
    uint32_t head,
    int64_t value,
) noexcept nogil:
    """Pack int64 value into buffer at offset."""

    buf[head] = <unsigned char>(value & 0xff)
    buf[head + 1] = <unsigned char>((value >> 8) & 0xff)
    buf[head + 2] = <unsigned char>((value >> 16) & 0xff)
    buf[head + 3] = <unsigned char>((value >> 24) & 0xff)
    buf[head + 4] = <unsigned char>((value >> 32) & 0xff)
    buf[head + 5] = <unsigned char>((value >> 40) & 0xff)
    buf[head + 6] = <unsigned char>((value >> 48) & 0xff)
    buf[head + 7] = <unsigned char>((value >> 56) & 0xff)


cdef void write_uint8(
    unsigned char* buf,
    uint32_t head,
    uint8_t value,
) noexcept nogil:
    """Pack uint8 value into buffer at offset."""

    buf[head] = <unsigned char>value


cdef void write_uint16(
    unsigned char* buf,
    uint32_t head,
    uint16_t value,
) noexcept nogil:
    """Pack int16 value into buffer at offset."""

    buf[head] = <unsigned char>(value & 0xff)
    buf[head + 1] = <unsigned char>((value >> 8) & 0xff)


cdef void write_uint32(
    unsigned char* buf,
    uint32_t head,
    uint32_t value,
) noexcept nogil:
    """Pack uint32 value into buffer at offset."""

    buf[head] = <unsigned char>(value & 0xff)
    buf[head + 1] = <unsigned char>((value >> 8) & 0xff)
    buf[head + 2] = <unsigned char>((value >> 16) & 0xff)
    buf[head + 3] = <unsigned char>((value >> 24) & 0xff)


cdef void write_uint64(
    unsigned char* buf,
    uint32_t head,
    uint64_t value,
) noexcept nogil:
    """Pack uint64 value into buffer at offset."""

    buf[head] = <unsigned char>(value & 0xff)
    buf[head + 1] = <unsigned char>((value >> 8) & 0xff)
    buf[head + 2] = <unsigned char>((value >> 16) & 0xff)
    buf[head + 3] = <unsigned char>((value >> 24) & 0xff)
    buf[head + 4] = <unsigned char>((value >> 32) & 0xff)
    buf[head + 5] = <unsigned char>((value >> 40) & 0xff)
    buf[head + 6] = <unsigned char>((value >> 48) & 0xff)
    buf[head + 7] = <unsigned char>((value >> 56) & 0xff)


cdef void write_float32(
    unsigned char* buf,
    uint32_t head,
    float value,
) noexcept nogil:
    """Pack float value into buffer at offset."""

    cdef uint32_t bits
    memcpy(&bits, &value, 4)
    write_uint32(buf, head, bits)


cdef void write_float64(
    unsigned char* buf,
    uint32_t head,
    double value,
) noexcept nogil:
    """Pack double value into buffer at offset."""

    cdef uint64_t bits
    memcpy(&bits, &value, 8)
    write_uint64(buf, head, bits)
