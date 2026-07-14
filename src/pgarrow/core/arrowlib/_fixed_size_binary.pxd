from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.table cimport Table


cdef class FixedSizeBinary:
    cdef Table _tab
    cpdef size_t bytewidth(self)


cpdef void start(Builder builder)
cpdef void add_bytewidth(Builder builder, size_t bytewidth)
cpdef size_t end(Builder builder)
