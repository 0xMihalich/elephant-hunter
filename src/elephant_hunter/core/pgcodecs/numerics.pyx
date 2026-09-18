from libc.stdint cimport int16_t, int32_t, uint16_t, uint64_t
from libc.string cimport memcpy, memset

from elephant_hunter.core.pgcodecs.io cimport read_int16
from elephant_hunter.core.nested cimport NestedBufferCollector


cdef int16_t NAN = 0xc000
cdef int16_t NEGATIVE = 0x4000


cdef void numeric_codec(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Convert numeric bytes pgcopy into decimal128 bytes arrow."""

    cdef int16_t ndigits, sign, digit
    cdef bint is_nan, is_negative
    cdef unsigned char[16] decimal
    cdef int i, start, num_digits = 0
    cdef uint64_t low = 0
    cdef uint64_t high = 0
    cdef uint64_t new_low, new_high, carry = 0
    cdef uint16_t[128] digits
    ndigits = read_int16(pgcopy_buffer)
    pgcopy_buffer[0] += 2
    sign = read_int16(pgcopy_buffer)
    pgcopy_buffer[0] += 2
    is_nan = sign == NAN
    is_negative = sign == NEGATIVE

    if is_nan or ndigits < 0 or ndigits * 4 > 128:
        memset(arrow_buffer[0], 0, 16)

        # read_int16 above already advanced the cursor past the 8-byte
        # header. Skip the digit body (if any) so the cursor lands at the
        # end of this value, matching the else branch below.
        if ndigits > 0:
            pgcopy_buffer[0] += ndigits * 2

    else:
        for i in range(ndigits):
            digit = read_int16(pgcopy_buffer)
            digits[num_digits] = digit // 1000
            digits[num_digits + 1] = (digit // 100) % 10
            digits[num_digits + 2] = (digit // 10) % 10
            digits[num_digits + 3] = digit % 10
            num_digits += 4

        start = 0

        while start < num_digits and digits[start] == 0:
            start += 1

        if start == num_digits:
            memset(arrow_buffer[0], 0, 16)
        else:
            for i in range(start, num_digits):
                new_low = low * 10 + digits[i]

                if new_low < low:
                    carry = 1

                new_high = high * 10 + carry
                low = new_low
                high = new_high

            if is_negative:
                low = ~low
                high = ~high
                low += 1

                if low == 0:
                    high += 1

            for i in range(8):
                decimal[i] = <unsigned char>(low & 0xff)
                decimal[8 + i] = <unsigned char>(high & 0xff)
                low >>= 8
                high >>= 8

            memcpy(arrow_buffer[0], decimal, 16)

    # pgcopy_buffer is already positioned at the end of this value: the two
    # read_int16 calls plus the two manual += 2 above consumed the 8-byte
    # header, and the digit body was consumed either by the else-branch loop
    # (read_int16 per digit) or by the explicit skip in the guard branch.
    arrow_buffer[0] += 16
