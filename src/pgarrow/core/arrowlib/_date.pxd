from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.table cimport Table


cdef enum DateUnit:
    DAY = 0
    MILLISECOND = 1


cdef class Date:
    cdef Table _tab
    cpdef size_t unit(self)


cpdef void start(Builder builder)
cpdef void add_unit(Builder builder, size_t unit)
cpdef size_t end(Builder builder)
