from libc.stdint cimport uint32_t

from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.flags cimport INT32FLAGS, UOFFSET, unpack
from pgarrow.core.arrowlib.table cimport Table


cdef class FixedSizeBinary:
    def __init__(self, buf: bytearray, pos: int) -> None:
        self._tab = Table(<unsigned char*>buf, <uint32_t>pos)

    @classmethod
    def get_root_as(cls, buf: bytearray, offset: int = 0) -> FixedSizeBinary:
        cdef uint32_t n
        unpack(UOFFSET.flag_id, <const unsigned char*>buf, offset, <void*>&n)
        return cls(buf, n + offset)

    cpdef size_t bytewidth(self):
        cdef uint32_t o = self._tab.offset(4)

        if o != 0:
            return self._tab.get(INT32FLAGS, o + self._tab.pos)

        return 0


cpdef void start(Builder builder):
    builder.start_object(1)


cpdef void add_bytewidth(Builder builder, size_t bytewidth):
    builder.prepend_int32_slot(0, bytewidth, 0)


cpdef size_t end(Builder builder):
    return builder.end_object()
