from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.table cimport Table


cdef enum TimeUnit:
    SECOND = 0
    MILLISECOND = 1
    MICROSECOND = 2
    NANOSECOND = 3


cdef class Time:
    cdef Table _tab
    cpdef size_t unit(self)
    cpdef size_t bytewidth(self)


cpdef void start(Builder builder)
cpdef void add_unit(Builder builder, size_t unit)
cpdef void add_bitwidth(Builder builder, size_t bytewidth)
cpdef size_t end(Builder builder)
