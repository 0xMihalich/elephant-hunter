from libc.stdint cimport int64_t, uint32_t

from pgarrow.core.arrowlib.buffer cimport Buffer
from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.field_node cimport FieldNode
from pgarrow.core.arrowlib.flags cimport INT64FLAGS, UOFFSET, unpack
from pgarrow.core.arrowlib.table cimport Table


cdef class RecordBatch:
    def __init__(self, buf: bytearray, pos: int) -> None:
        self._tab = Table(<unsigned char*>buf, <uint32_t>pos)

    @classmethod
    def get_root_as(cls, buf: bytearray, offset: int = 0) -> RecordBatch:
        cdef uint32_t n
        unpack(UOFFSET.flag_id, <const unsigned char*>buf, offset, <void*>&n)
        return cls(buf, n + offset)

    cpdef int64_t length(self):
        cdef uint32_t o = self._tab.offset(4)

        if o != 0:
            return self._tab.get(INT64FLAGS, o + self._tab.pos)

        return 0

    cpdef FieldNode nodes(self, size_t j):
        cdef uint32_t o = self._tab.offset(6)
        cdef size_t pos

        if o != 0:
            pos = self._tab.vector(o)
            pos += j * 16
            return FieldNode(self._tab.buf, pos)

        return None

    cpdef uint32_t nodes_length(self):
        cdef uint32_t o = self._tab.offset(6)

        if o != 0:
            return self._tab.vector_len(o)

        return 0

    cpdef bint nodes_is_none(self):
        cdef uint32_t o = self._tab.offset(6)
        return o == 0

    cpdef Buffer buffers(self, size_t j):
        cdef uint32_t o = self._tab.offset(8)
        cdef size_t pos

        if o != 0:
            pos = self._tab.vector(o)
            pos += j * 16
            return Buffer(self._tab.buf, pos)

        return None

    cpdef uint32_t buffers_length(self):
        cdef uint32_t o = self._tab.offset(8)

        if o != 0:
            return self._tab.vector_len(o)

        return 0

    cpdef bint buffers_is_none(self):
        cdef uint32_t o = self._tab.offset(8)
        return o == 0

    cpdef uint32_t variadic_buffer_counts(self, size_t j):
        cdef uint32_t off, o = self._tab.offset(12)

        if o != 0:
            off = self._tab.vector(o)
            off += j * 8
            return self._tab.get(INT64FLAGS, off)

        return 0

    cpdef uint32_t variadic_buffer_counts_length(self):
        cdef uint32_t o = self._tab.offset(12)

        if o != 0:
            return self._tab.vector_len(o)

        return 0

    cpdef bint variadic_buffer_counts_is_none(self):
        cdef uint32_t o = self._tab.offset(12)
        return o == 0


cpdef void start(Builder builder):
    builder.start_object(5)


cpdef void add_length(Builder builder, size_t length):
    builder.prepend_int64_slot(0, length, 0)


cpdef void add_nodes(Builder builder, size_t nodes):
    builder.prepend_uoffset_relative_slot(1, nodes, 0)


cpdef size_t start_nodes_vector(Builder builder, size_t num_elems):
    return builder.start_vector(16, num_elems, 8)


cpdef void add_buffers(Builder builder, size_t buffers):
    builder.prepend_uoffset_relative_slot(2, buffers, 0)


cpdef size_t start_buffers_vector(Builder builder, size_t num_elems):
    return builder.start_vector(16, num_elems, 8)


cpdef void add_variadic_buffer_counts(Builder builder, size_t variadic_buffer_counts):
    builder.prepend_uoffset_relative_slot(4, variadic_buffer_counts, 0)


cpdef size_t start_variadic_buffer_counts_vector(Builder builder, size_t num_elems):
    return builder.start_vector(8, num_elems, 8)


cpdef size_t end(Builder builder):
    return builder.end_object()
