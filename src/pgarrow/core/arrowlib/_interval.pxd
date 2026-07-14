from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.table cimport Table


cdef enum IntervalUnit:
    YEAR_MONTH = 0
    DAY_TIME = 1
    MONTH_DAY_NANO = 2


cdef class Interval:
    cdef Table _tab
    cpdef size_t unit(self)


cpdef void start(Builder builder)
cpdef void add_unit(Builder builder, size_t unit)
cpdef size_t end(Builder builder)
