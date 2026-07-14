
from libc.stdint cimport int16_t, int32_t, int64_t, uint8_t, uint32_t


cdef double read_double(const unsigned char** pgcopy_buffer) noexcept nogil
cdef float read_float(const unsigned char** pgcopy_buffer) noexcept nogil
cdef int16_t read_int16(const unsigned char** pgcopy_buffer) noexcept nogil
cdef int32_t read_int32(const unsigned char** pgcopy_buffer) noexcept nogil
cdef int64_t read_int64(const unsigned char** pgcopy_buffer) noexcept nogil
cdef uint8_t read_uint8(const unsigned char** pgcopy_buffer) noexcept nogil
cdef uint32_t read_uint32(const unsigned char** pgcopy_buffer) noexcept nogil
cdef void write_int16(unsigned char** arrow_buffer, int16_t value) noexcept nogil
cdef void write_int32(unsigned char** arrow_buffer, int32_t value) noexcept nogil
cdef void write_int64(unsigned char** arrow_buffer, int64_t value) noexcept nogil
cdef void write_uint32(unsigned char** arrow_buffer, uint32_t value) noexcept nogil
