from libc.stdint cimport uint32_t

from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.flags cimport UOFFSET, unpack
from pgarrow.core.arrowlib.table cimport Table


cdef class KeyValue:
    def __init__(self, buf: bytearray, pos: int) -> None:
        self._tab = Table(<unsigned char*>buf, <uint32_t>pos)

    @classmethod
    def get_root_as(cls, buf: bytearray, offset: int = 0) -> KeyValue:
        cdef uint32_t n
        unpack(UOFFSET.flag_id, <const unsigned char*>buf, offset, <void*>&n)
        return cls(buf, n + offset)

    cpdef bytes key(self):
        cdef uint32_t o = self._tab.offset(4)

        if o != 0:
            return self._tab.string(o + self._tab.pos)

        return None

    cpdef bytes value(self):
        cdef uint32_t o = self._tab.offset(6)

        if o != 0:
            return self._tab.string(o + self._tab.pos)

        return None


cpdef void start(Builder builder):
    builder.start_object(2)


cpdef void add_key(Builder builder, size_t key):
    builder.prepend_uoffset_relative_slot(0, key, 0)


cpdef void add_value(Builder builder, size_t value):
    builder.prepend_uoffset_relative_slot(1, value, 0)


cpdef size_t end(Builder builder):
    return builder.end_object()
