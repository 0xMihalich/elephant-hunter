from libc.stdint cimport uint32_t

from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.flags cimport UOFFSET, unpack
from pgarrow.core.arrowlib.table cimport Table


cdef class Binary:
    def __init__(self, buf: bytearray, pos: int) -> None:
        self._tab = Table(<unsigned char*>buf, <uint32_t>pos)

    @classmethod
    def get_root_as(cls, buf: bytearray, offset: int = 0) -> Binary:
        cdef uint32_t n
        unpack(UOFFSET.flag_id, <const unsigned char*>buf, offset, <void*>&n)
        return cls(buf, n + offset)


cpdef void start(Builder builder):
    builder.start_object(0)


cpdef size_t end(Builder builder):
    return builder.end_object()
