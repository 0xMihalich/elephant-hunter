from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.table cimport Table


cdef class Timestamp:
    cdef Table _tab
    cpdef size_t unit(self)
    cpdef bytes timezone(self)


cpdef void start(Builder builder)
cpdef void add_unit(Builder builder, size_t unit)
cpdef void add_timezone(Builder builder, size_t timezone)
cpdef size_t end(Builder builder)
