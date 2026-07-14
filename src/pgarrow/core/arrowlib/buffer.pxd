from libc.stdint cimport int64_t

from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.table cimport Table


cdef class Buffer:
    cdef Table _tab
    cpdef int64_t offset(self)
    cpdef int64_t length(self)


cpdef size_t create_buffer(Builder builder, int64_t offset, int64_t length)
