from libc.stdint cimport uint32_t

from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.flags cimport BOOLFLAGS, INT32FLAGS, UOFFSET, unpack
from pgarrow.core.arrowlib.table cimport Table


cdef class Int:
    def __init__(self, buf: bytearray, pos: int) -> None:
        self._tab = Table(<unsigned char*>buf, <uint32_t>pos)

    @classmethod
    def get_root_as(cls, buf: bytearray, offset: int = 0) -> Int:
        cdef uint32_t n
        unpack(UOFFSET.flag_id, <const unsigned char*>buf, offset, <void*>&n)
        return cls(buf, n + offset)

    cpdef size_t bitwidth(self):
        cdef uint32_t o = self._tab.offset(4)

        if o != 0:
            return self._tab.get(INT32FLAGS, o + self._tab.pos)

        return 0

    cpdef bint is_signed(self):
        cdef uint32_t o = self._tab.offset(6)

        if o != 0:
            return <bint>self._tab.get(BOOLFLAGS, o + self._tab.pos)

        return False


cpdef void start(Builder builder):
    builder.start_object(2)


cpdef void add_bitwidth(Builder builder, size_t bitwidth):
    builder.prepend_int32_slot(0, bitwidth, 0)


cpdef void add_is_signed(Builder builder, bint is_signed):
    builder.prepend_bool_slot(1, is_signed, 0)


cpdef size_t end(Builder builder):
    return builder.end_object()
