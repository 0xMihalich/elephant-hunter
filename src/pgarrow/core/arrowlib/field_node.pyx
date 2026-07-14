from libc.stdint cimport uint32_t

from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.flags cimport INT64FLAGS
from pgarrow.core.arrowlib.table cimport Table


cdef class FieldNode:
    def __init__(self, buf: bytearray, pos: int) -> None:
        self._tab = Table(<unsigned char*>buf, <uint32_t>pos)

    @classmethod
    def size_of(cls) -> int:
        return 16

    cpdef uint32_t length(self):
        return self._tab.get(INT64FLAGS, self._tab.pos)

    cpdef uint32_t null_count(self):
        return self._tab.get(INT64FLAGS, self._tab.pos + 8)


cpdef size_t create_field_node(Builder builder, size_t length, size_t null_count):
    builder.prep(8, 16)
    builder.prepend_int64(null_count)
    builder.prepend_int64(length)
    return builder.offset()
