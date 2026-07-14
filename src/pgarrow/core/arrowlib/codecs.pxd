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


cdef bint read_bool(const unsigned char* buf, uint32_t head) noexcept nogil
cdef int8_t read_int8(const unsigned char* buf, uint32_t head) noexcept nogil
cdef int16_t read_int16(const unsigned char* buf, uint32_t head) noexcept nogil
cdef int32_t read_int32(const unsigned char* buf, uint32_t head) noexcept nogil
cdef int64_t read_int64(const unsigned char* buf, uint32_t head) noexcept nogil
cdef uint8_t read_uint8(const unsigned char* buf, uint32_t head) noexcept nogil
cdef uint16_t read_uint16(const unsigned char* buf, uint32_t head) noexcept nogil
cdef uint32_t read_uint32(const unsigned char* buf, uint32_t head) noexcept nogil
cdef uint64_t read_uint64(const unsigned char* buf, uint32_t head) noexcept nogil
cdef float read_float32(const unsigned char* buf, uint32_t head) noexcept nogil
cdef double read_float64(const unsigned char* buf, uint32_t head) noexcept nogil
cdef void write_bool(unsigned char* buf, uint32_t head, bint value) noexcept nogil
cdef void write_int8(unsigned char* buf, uint32_t head, int8_t value) noexcept nogil
cdef void write_int16(unsigned char* buf, uint32_t head, int16_t value) noexcept nogil
cdef void write_int32(unsigned char* buf, uint32_t head, int32_t value) noexcept nogil
cdef void write_int64(unsigned char* buf, uint32_t head, int64_t value) noexcept nogil
cdef void write_uint8(unsigned char* buf, uint32_t head, uint8_t value) noexcept nogil
cdef void write_uint16(unsigned char* buf, uint32_t head, uint16_t value) noexcept nogil
cdef void write_uint32(unsigned char* buf, uint32_t head, uint32_t value) noexcept nogil
cdef void write_uint64(unsigned char* buf, uint32_t head, uint64_t value) noexcept nogil
cdef void write_float32(unsigned char* buf, uint32_t head, float value) noexcept nogil
cdef void write_float64(unsigned char* buf, uint32_t head, double value) noexcept nogil
