from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.table cimport Table


cdef class Decimal:
    cdef Table _tab
    cpdef size_t precision(self)
    cpdef size_t scale(self)
    cpdef size_t bitwidth(self)


cpdef void start(Builder builder)
cpdef void add_precision(Builder builder, size_t precision)
cpdef void add_scale(Builder builder, size_t scale)
cpdef void add_bitwidth(Builder builder, size_t bitwidth)
cpdef size_t end(Builder builder)
