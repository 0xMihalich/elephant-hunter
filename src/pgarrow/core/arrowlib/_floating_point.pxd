from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.table cimport Table


cdef enum Precision:
    HALF = 0
    SINGLE = 1
    DOUBLE = 2


cdef class FloatingPoint:
    cdef Table _tab
    cpdef size_t precision(self)


cpdef void start(Builder builder)
cpdef void add_precision(Builder builder, size_t precision)
cpdef size_t end(Builder builder)
