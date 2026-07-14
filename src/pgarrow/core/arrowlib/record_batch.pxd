from libc.stdint cimport int64_t, uint32_t

from pgarrow.core.arrowlib.buffer cimport Buffer
from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.field_node cimport FieldNode
from pgarrow.core.arrowlib.table cimport Table


cdef class RecordBatch:
    cdef Table _tab
    cpdef int64_t length(self)
    cpdef FieldNode nodes(self, size_t j)
    cpdef uint32_t nodes_length(self)
    cpdef bint nodes_is_none(self)
    cpdef Buffer buffers(self, size_t j)
    cpdef uint32_t buffers_length(self)
    cpdef bint buffers_is_none(self)
    cpdef uint32_t variadic_buffer_counts(self, size_t j)
    cpdef uint32_t variadic_buffer_counts_length(self)
    cpdef bint variadic_buffer_counts_is_none(self)


cpdef void start(Builder builder)
cpdef void add_length(Builder builder, size_t length)
cpdef void add_nodes(Builder builder, size_t nodes)
cpdef size_t start_nodes_vector(Builder builder, size_t num_elems)
cpdef void add_buffers(Builder builder, size_t buffers)
cpdef size_t start_buffers_vector(Builder builder, size_t num_elems)
cpdef void add_variadic_buffer_counts(Builder builder, size_t variadic_buffer_counts)
cpdef size_t start_variadic_buffer_counts_vector(Builder builder, size_t num_elems)
cpdef size_t end(Builder builder)
