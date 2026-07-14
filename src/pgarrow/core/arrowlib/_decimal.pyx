from libc.stdint cimport uint32_t

from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.flags cimport INT32FLAGS, UOFFSET, unpack
from pgarrow.core.arrowlib.table cimport Table


cdef class Decimal:
    def __init__(self, buf: bytearray, pos: int) -> None:
        self._tab = Table(<unsigned char*>buf, <uint32_t>pos)

    @classmethod
    def get_root_as(cls, buf: bytearray, offset: int = 0) -> Decimal:
        cdef uint32_t n
        unpack(UOFFSET.flag_id, <const unsigned char*>buf, offset, <void*>&n)
        return cls(buf, n + offset)

    cpdef size_t precision(self):
        cdef uint32_t o = self._tab.offset(4)

        if o != 0:
            return self._tab.get(INT32FLAGS, o + self._tab.pos)

        return 0

    cpdef size_t scale(self):
        cdef uint32_t o = self._tab.offset(6)

        if o != 0:
            return self._tab.get(INT32FLAGS, o + self._tab.pos)

        return 0

    cpdef size_t bitwidth(self):
        cdef uint32_t o = self._tab.offset(8)

        if o != 0:
            return self._tab.get(INT32FLAGS, o + self._tab.pos)

        return 128


cpdef void start(Builder builder):
    builder.start_object(3)


cpdef void add_precision(Builder builder, size_t precision):
    builder.prepend_int32_slot(0, precision, 0)


cpdef void add_scale(Builder builder, size_t scale):
    builder.prepend_int32_slot(1, scale, 0)


cpdef void add_bitwidth(Builder builder, size_t bitwidth):
    builder.prepend_int32_slot(2, bitwidth, 128)


cpdef size_t end(Builder builder):
    return builder.end_object()
