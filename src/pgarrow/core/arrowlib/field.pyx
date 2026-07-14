from libc.stdint cimport uint8_t, uint32_t

from pgarrow.core.arrowlib._key_value cimport KeyValue
from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.flags cimport BOOLFLAGS, UINT8FLAGS, UOFFSET, unpack
from pgarrow.core.arrowlib.table cimport Table


cdef class Field:
    def __init__(self, buf: bytearray, pos: int) -> None:
        self._tab = Table(<unsigned char*>buf, <uint32_t>pos)

    @classmethod
    def get_root_as(cls, buf: bytearray, offset: int = 0) -> Field:
        cdef uint32_t n
        unpack(UOFFSET.flag_id, <const unsigned char*>buf, offset, <void*>&n)
        return cls(buf, n + offset)

    cpdef bytes name(self):
        cdef uint32_t o = self._tab.offset(4)

        if o != 0:
            return self._tab.string(o + self._tab.pos)

        return None

    cpdef bint nullable(self):
        cdef uint32_t o = self._tab.offset(6)

        if o != 0:
            return <bint>self._tab.get(BOOLFLAGS, o + self._tab.pos)

        return False

    cpdef uint8_t type_type(self):
        cdef uint32_t o = self._tab.offset(8)

        if o != 0:
            return <uint8_t>self._tab.get(UINT8FLAGS, o + self._tab.pos)

        return 0

    cpdef Table type(self):
        cdef uint32_t o = self._tab.offset(10)
        cdef Table obj

        if o != 0:
            obj = Table(<unsigned char*>0, 0)
            self._tab.union(obj, o)
            return obj

        return None

    cpdef Field children(self, size_t j):
        cdef uint32_t o = self._tab.offset(14)
        cdef size_t vector, pos

        if o != 0:
            vector = self._tab.vector(o)
            vector += j * 4
            pos = self._tab.indirect(vector)
            return Field(self._tab.buf, pos)

        return None

    cpdef uint32_t children_length(self):
        cdef uint32_t o = self._tab.offset(14)

        if o != 0:
            return self._tab.vector_len(o)

        return 0

    cpdef bint children_is_none(self):
        cdef uint32_t o = self._tab.offset(14)
        return o == 0

    cpdef KeyValue custom_metadata(self, size_t j):
        cdef uint32_t o = self._tab.offset(16)
        cdef size_t vector, pos

        if o != 0:
            vector = self._tab.vector(o)
            vector += j * 4
            pos = self._tab.indirect(vector)
            return KeyValue(self._tab.buf, pos)

        return None

    cpdef uint32_t custom_metadata_length(self):
        cdef uint32_t o = self._tab.offset(16)

        if o != 0:
            return self._tab.vector_len(o)

        return 0

    cpdef bint custom_metadata_is_none(self):
        cdef uint32_t o = self._tab.offset(16)
        return o == 0


cpdef void start(Builder builder):
    builder.start_object(7)


cpdef void add_name(Builder builder, size_t name):
    builder.prepend_uoffset_relative_slot(0, name, 0)


cpdef void add_nullable(Builder builder, bint nullable):
    builder.prepend_bool_slot(1, nullable, 0)


cpdef void add_type_type(Builder builder, size_t type_type):
    builder.prepend_uint8_slot(2, type_type, 0)


cpdef void add_type(Builder builder, size_t type):
    builder.prepend_uoffset_relative_slot(3, type, 0)


cpdef void add_children(Builder builder, size_t children):
    builder.prepend_uoffset_relative_slot(5, children, 0)


cpdef size_t start_children_vector(Builder builder, size_t num_elems):
    return builder.start_vector(4, num_elems, 4)


cpdef size_t create_children_vector(Builder builder, list data):
    return builder.create_vector_of_tables(data)


cpdef void add_custom_metadata(Builder builder, size_t custom_metadata):
    builder.prepend_uoffset_relative_slot(6, custom_metadata, 0)


cpdef size_t start_custom_metadata_vector(Builder builder, size_t num_elems):
    return builder.start_vector(4, num_elems, 4)


cpdef size_t create_custom_metadata_vector(Builder builder, list data):
    return builder.create_vector_of_tables(data)


cpdef size_t end(Builder builder):
    return builder.end_object()
