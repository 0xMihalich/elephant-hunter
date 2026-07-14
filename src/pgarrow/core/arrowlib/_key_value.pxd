from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.table cimport Table


cdef class KeyValue:
    cdef Table _tab
    cpdef bytes key(self)
    cpdef bytes value(self)


cpdef void start(Builder builder)
cpdef void add_key(Builder builder, size_t key)
cpdef void add_value(Builder builder, size_t value)
cpdef size_t end(Builder builder)
