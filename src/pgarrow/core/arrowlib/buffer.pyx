from libc.stdint cimport int64_t, uint32_t

from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.flags cimport INT64FLAGS
from pgarrow.core.arrowlib.table cimport Table


cdef class Buffer:
    def __init__(self, buf: bytearray, pos: int) -> None:
        self._tab = Table(<unsigned char*>buf, <uint32_t>pos)

    @classmethod
    def size_of(cls) -> int:
        return 16

    cpdef int64_t offset(self):
        return <int64_t>self._tab.get(INT64FLAGS, self._tab.pos)

    cpdef int64_t length(self):
        return <int64_t>self._tab.get(INT64FLAGS, self._tab.pos + 8)


cpdef size_t create_buffer(Builder builder, int64_t offset, int64_t length):
    builder.prep(8, 16)
    builder.prepend_int64(length)
    builder.prepend_int64(offset)
    return builder.offset()
