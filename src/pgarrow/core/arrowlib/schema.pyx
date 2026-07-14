from libc.stdint cimport int16_t, int64_t, uint32_t

from pgarrow.core.arrowlib._key_value cimport KeyValue
from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.field cimport Field
from pgarrow.core.arrowlib.flags cimport INT16FLAGS, INT64FLAGS, UOFFSET, unpack
from pgarrow.core.arrowlib.table cimport Table


cdef class Schema:
    def __init__(self, buf: bytearray, pos: int) -> None:
        self._tab = Table(<unsigned char*>buf, <uint32_t>pos)

    @classmethod
    def get_root_as(cls, buf: bytearray, offset: int = 0) -> Schema:
        cdef uint32_t n
        unpack(UOFFSET.flag_id, <const unsigned char*>buf, offset, <void*>&n)
        return cls(buf, n + offset)

    cpdef int16_t endianness(self):
        cdef uint32_t o = self._tab.offset(4)

        if o != 0:
            return self._tab.get(INT16FLAGS, o + self._tab.pos)

        return 0

    cpdef Field fields(self, size_t j):
        cdef uint32_t off, pos, o = self._tab.offset(6)

        if o != 0:
            off = self._tab.vector(o)
            off += j * 4
            pos = self._tab.indirect(off)
            return Field(self._tab.buf, pos)

        return None

    cpdef uint32_t fields_length(self):
        cdef uint32_t o = self._tab.offset(6)

        if o != 0:
            return self._tab.vector_len(o)

        return 0

    cpdef bint fields_is_none(self):
        cdef uint32_t o = self._tab.offset(6)
        return o == 0

    cpdef KeyValue custom_metadata(self, size_t j):
        cdef uint32_t off, pos, o = self._tab.offset(8)

        if o != 0:
            off = self._tab.vector(o)
            off += j * 4
            pos = self._tab.indirect(off)
            return KeyValue(self._tab.buf, pos)

        return None

    cpdef uint32_t custom_metadata_length(self):
        cdef uint32_t o = self._tab.offset(8)

        if o != 0:
            return self._tab.vector_len(o)

        return 0

    cpdef bint custom_metadata_is_none(self):
        cdef uint32_t o = self._tab.offset(8)
        return o == 0

    cpdef int64_t features(self, size_t j):
        cdef uint32_t o = self._tab.offset(10)

        if o != 0:
            a = self._tab.vector(o)
            return self._tab.get(INT64FLAGS, a + (j * 8))

        return 0

    cpdef uint32_t features_length(self):
        cdef uint32_t o = self._tab.offset(10)

        if o != 0:
            return self._tab.vector_len(o)

        return 0

    cpdef bint features_is_none(self):
        cdef uint32_t o = self._tab.offset(10)
        return o == 0


cpdef void start(Builder builder):
    builder.start_object(4)


cpdef void add_endianness(Builder builder, size_t endianness):
    builder.prepend_int16_slot(0, endianness, 0)


cpdef void add_fields(Builder builder, size_t fields):
    builder.prepend_uoffset_relative_slot(1, fields, 0)


cpdef size_t start_fields_vector(Builder builder, size_t num_elems):
    return builder.start_vector(4, num_elems, 4)


cpdef size_t create_fields_vector(Builder builder, list data):
    return builder.create_vector_of_tables(data)


cpdef void add_custom_metadata(Builder builder, size_t custom_metadata):
    builder.prepend_uoffset_relative_slot(2, custom_metadata, 0)


cpdef size_t start_custom_metadata_vector(Builder builder, size_t num_elems):
    return builder.start_vector(4, num_elems, 4)


cpdef size_t create_custom_metadata_vector(Builder builder, list data):
    return builder.create_vector_of_tables(data)


cpdef void add_features(Builder builder, size_t features):
    builder.prepend_uoffset_relative_slot(3, features, 0)


cpdef size_t start_features_vector(Builder builder, size_t num_elems):
    return builder.start_vector(8, num_elems, 8)


cpdef size_t create_features_vector(Builder builder, list data):
    cdef size_t length = len(data)
    cdef int64_t value
    builder.start_vector(8, length, 8)

    for value in reversed(data):
        builder.prepend_int64(value)

    return builder.end_vector()


cpdef size_t end(Builder builder):
    return builder.end_object()
