from cython cimport final
from libc.stdint cimport uint32_t

from elephant_hunter.core.arrowlib.flags cimport Flags, SOFFSET, UOFFSET, VOFFSET, unpack


@final
cdef class Table:
    """Table wraps a byte slice and provides read access to its data.

    The variable `pos` indicates the root of the FlatBuffers object therein.
    """

    def __cinit__(self, unsigned char* buf, uint32_t pos):
        self.buf = buf
        self.pos = pos

    cdef uint32_t get(self, Flags flags, uint32_t off) noexcept nogil:
        """Get retrieves a value of the type specified by `flags`  at the

        given offset.
        """

        cdef uint32_t value
        unpack(flags.flag_id, <const unsigned char*>self.buf, off, <void*>&value)
        return value

    cdef uint32_t offset(self, uint32_t vtable_offset) noexcept nogil:
        """Offset provides access into the Table's vtable.

        Deprecated fields are ignored by checking the vtable's length.
        """

        cdef uint32_t vtable = self.pos - self.get(SOFFSET, self.pos)
        cdef uint32_t vtable_end = self.get(VOFFSET, vtable)

        if vtable_offset < vtable_end:
            return self.get(VOFFSET, vtable + vtable_offset)

        return 0

    cdef bytes string(self, uint32_t off):
        """String gets a string from data stored inside the flatbuffer."""

        cdef uint32_t start, length
        off += self.get(UOFFSET, off)
        start = off + UOFFSET.bytewidth
        length = self.get(UOFFSET, off)
        return self.buf[start: start + length]

    cdef void union(self, Table table, uint32_t off) noexcept nogil:
        """Union initializes any Table-derived type to point to the union at

        the given offset.
        """

        off += self.pos
        table.pos = self.indirect(off)
        table.buf = self.buf

    cdef uint32_t indirect(self, uint32_t off) noexcept nogil:
        """Indirect retrieves the relative offset stored at `offset`."""

        return off + self.get(UOFFSET, off)

    cdef uint32_t vector_len(self, uint32_t off) noexcept nogil:
        """VectorLen retrieves the length of the vector whose offset is stored

        at "off" in this object.
        """

        off += self.pos
        off += self.get(UOFFSET, off)
        return self.get(UOFFSET, off)

    cdef uint32_t vector(self, uint32_t off) noexcept nogil:
        """Vector retrieves the start of data of the vector whose offset is

        stored at "off" in this object.
        """

        cdef uint32_t x
        off += self.pos
        x = off + self.get(UOFFSET, off)
        x += UOFFSET.bytewidth
        return x
