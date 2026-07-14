from libc.stdint cimport int16_t, int64_t, uint8_t, uint32_t

from pgarrow.core.arrowlib._key_value cimport KeyValue
from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.table cimport Table
from pgarrow.core.arrowlib.flags cimport (
    INT16FLAGS,
    INT64FLAGS,
    UINT8FLAGS,
    UOFFSET,
    unpack,
)


cdef class Message:
    def __init__(self, buf: bytearray, pos: int) -> None:
        self._tab = Table(<unsigned char*>buf, <uint32_t>pos)

    @classmethod
    def get_root_as(cls, buf: bytearray, offset: int = 0) -> Message:
        cdef uint32_t n
        unpack(UOFFSET.flag_id, <const unsigned char*>buf, offset, <void*>&n)
        return cls(buf, n + offset)

    cpdef int16_t version(self):
        cdef uint32_t o = self._tab.offset(4)

        if o != 0:
            return self._tab.get(INT16FLAGS, o + self._tab.pos)

        return 0

    cpdef uint8_t header_type(self):
        cdef uint32_t o = self._tab.offset(6)

        if o != 0:
            return self._tab.get(UINT8FLAGS, o + self._tab.pos)

        return 0

    cpdef Table header(self):
        cdef uint32_t o = self._tab.offset(8)
        cdef Table obj

        if o != 0:
            obj = Table(bytearray(), 0)
            self._tab.union(obj, o)
            return obj

        return None

    cpdef int64_t body_length(self):
        cdef uint32_t o = self._tab.offset(10)

        if o != 0:
            return self._tab.get(INT64FLAGS, o + self._tab.pos)

        return 0

    cpdef KeyValue custom_metadata(self, size_t j):
        cdef uint32_t o = self._tab.offset(12)
        cdef size_t vector, pos

        if o != 0:
            vector = self._tab.vector(o)
            vector += j * 4
            pos = self._tab.indirect(vector)
            return KeyValue(self._tab.buf, pos)

        return None

    cpdef uint32_t custom_metadata_length(self):
        cdef uint32_t o = self._tab.offset(12)
 
        if o != 0:
            return self._tab.vector_len(o)
 
        return 0

    cpdef bint custom_metadata_is_none(self):
        cdef uint32_t o = self._tab.offset(12)
        return o == 0


cpdef void start(Builder builder):
    builder.start_object(5)


cpdef void add_version(Builder builder, size_t version):
    builder.prepend_int16_slot(0, version, 0)


cpdef void add_header_type(Builder builder, size_t header_type):
    builder.prepend_uint8_slot(1, header_type, 0)


cpdef void add_header(Builder builder, size_t header):
    builder.prepend_uoffset_relative_slot(2, header, 0)


cpdef void add_body_length(Builder builder, size_t body_length):
    builder.prepend_int64_slot(3, body_length, 0)


cpdef void add_custom_metadata(Builder builder, size_t custom_metadata):
    builder.prepend_uoffset_relative_slot(4, custom_metadata, 0)


cpdef size_t start_custom_metadata_vector(Builder builder, size_t num_elems):
    return builder.start_vector(4, num_elems, 4)


cpdef size_t create_custom_metadata_vector(Builder builder, list data):
    return builder.create_vector_of_tables(data)


cpdef size_t end(Builder builder):
    return builder.end_object()
