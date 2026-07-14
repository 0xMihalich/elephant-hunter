from libc.stdint cimport uint32_t

from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.flags cimport INT16FLAGS, UOFFSET, unpack
from pgarrow.core.arrowlib.table cimport Table


cdef class Interval:
    def __init__(self, buf: bytearray, pos: int) -> None:
        self._tab = Table(<unsigned char*>buf, <uint32_t>pos)

    @classmethod
    def get_root_as(cls, buf: bytearray, offset: int = 0) -> Interval:
        cdef uint32_t n
        unpack(UOFFSET.flag_id, <const unsigned char*>buf, offset, <void*>&n)
        return cls(buf, n + offset)

    cpdef size_t unit(self):
        cdef uint32_t o = self._tab.offset(4)

        if o != 0:
            return self._tab.get(INT16FLAGS, o + self._tab.pos)

        return 0


cpdef void start(Builder builder):
    builder.start_object(1)


cpdef void add_unit(Builder builder, size_t unit):
    builder.prepend_int16_slot(0, unit, 0)


cpdef size_t end(Builder builder):
    return builder.end_object()
