from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.table cimport Table


cdef class Int:
    cdef Table _tab
    cpdef size_t bitwidth(self)
    cpdef bint is_signed(self)


cpdef void start(Builder builder)
cpdef void add_bitwidth(Builder builder, size_t bitwidth)
cpdef void add_is_signed(Builder builder, bint is_signed)
cpdef size_t end(Builder builder)
