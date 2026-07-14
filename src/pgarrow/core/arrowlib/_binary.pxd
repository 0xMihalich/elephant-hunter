from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.table cimport Table


cdef class Binary:
    cdef Table _tab


cpdef void start(Builder builder)
cpdef size_t end(Builder builder)
