from libc.stdint cimport uint32_t

from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.table cimport Table


cdef class FieldNode:
    cdef Table _tab
    cpdef uint32_t length(self)
    cpdef uint32_t null_count(self)


cpdef size_t create_field_node(Builder builder, size_t length, size_t null_count)
