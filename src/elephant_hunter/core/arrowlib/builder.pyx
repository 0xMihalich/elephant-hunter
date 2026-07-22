from cython cimport final
from cpython.buffer cimport PyBUF_READ
from cpython.memoryview cimport PyMemoryView_FromMemory
from libc.stdint cimport (
    int16_t,
    int32_t,
    int64_t,
    uint8_t,
    uint16_t,
    uint32_t,
)
from libc.stdlib cimport free, malloc, realloc
from libc.string cimport memset, memcpy

from elephant_hunter.core.arrowlib.flags cimport (
    Flags,
    BOOLFLAGS,
    INT16FLAGS,
    INT64FLAGS,
    SOFFSET,
    UINT8FLAGS,
    UOFFSET,
    VOFFSET,
    pack,
)


cdef short FILE_IDENTIFIER_LENGTH = 4
cdef short VTABLE_METADATA_FIELDS = 2
cdef size_t MAX_BUFFER_SIZE = 2**31


@final
cdef class Builder:
    """A Builder is used to construct one or more FlatBuffers."""

    def __init__(self, initial_size: int = 1024) -> None:
        if not (0 <= initial_size <= MAX_BUFFER_SIZE):
            raise RuntimeError("Cannot create Builder larger than 2 gigabytes.")

        self.buf = <unsigned char*>malloc(initial_size)
        self.current_vtable = NULL
        self.capacity = <size_t>initial_size
        self.head = self.capacity
        self.minalign = 1
        self.object_end = 0
        self.vector_num_elems = 0
        self.vtable_length = 0
        self.vtables = {}
        self.nested = False
        self.force_defaults = False
        self.finished = False

    cdef void clear(self):
        self.vtables.clear()
        self.clear_current_vtable()
        self.object_end = 0
        self.vector_num_elems = 0
        self.vtable_length = 0
        self.head = self.capacity
        self.minalign = 1
        self.nested = False
        self.force_defaults = False
        self.finished = False

    cdef void clear_current_vtable(self) except *:
        if self.current_vtable != NULL:
            free(self.current_vtable)
            self.current_vtable = NULL

    cdef void assert_nested(self) except *:
        if not self.nested:
            raise RuntimeError()

    cdef void assert_not_nested(self) except *:
        if self.nested:
            raise RuntimeError()

    cdef void assert_struct_is_inline(self, int obj) except *:
        if obj != self.offset():
            raise RuntimeError(
                "Tried to write a Struct at an Offset that "
                "is different from the current Offset of the Builder."
            )

    cdef void assert_not_finished(self) except *:
        if not self.finished:
            raise RuntimeError()

    cdef size_t offset(self):
        return self.capacity - self.head

    cdef memoryview output(self) except *:
        self.assert_not_finished()
        cdef size_t size = self.capacity - self.head
        return PyMemoryView_FromMemory(<char*>(self.buf + self.head), size, PyBUF_READ)

    cdef void start_object(self, int numfields) except *:
        cdef int i
        self.vtable_length = numfields
        self.assert_not_nested()
        self.clear_current_vtable()
        self.current_vtable = <int*>malloc(numfields * sizeof(int))

        for i in range(numfields):
            self.current_vtable[i] = 0

        self.object_end = self.offset()
        self.nested = True

    cdef int end_object(self) except *:
        self.assert_nested()
        self.nested = False
        return self.write_vtable()

    cdef void pad(self, int n) noexcept:

        if n <= 0:
            return

        self.head -= n
        memset(self.buf + self.head, 0, n)

    cdef void grow_byte_buffer(self) except *:
        if self.capacity == MAX_BUFFER_SIZE:
            raise RuntimeError("Cannot grow buffer beyond 2 gigabytes")
        
        cdef size_t old_size, new_capacity = self.capacity * 2
        cdef unsigned char* new_buf

        if new_capacity > MAX_BUFFER_SIZE:
            new_capacity = MAX_BUFFER_SIZE
        elif new_capacity == 0:
            new_capacity = 1

        new_buf = <unsigned char*>realloc(self.buf, new_capacity)
        old_size = self.capacity - self.head
        memcpy(new_buf + new_capacity - old_size, new_buf + self.head, old_size)
        self.buf = new_buf
        self.head = new_capacity - old_size
        self.capacity = new_capacity

    cdef void prep(self, size_t size, size_t additional_bytes) except *:
        
        if size > self.minalign:
            self.minalign = size
        
        cdef size_t head = self.head
        cdef size_t align_size, needed, old_capacity
        align_size = (-(self.capacity - head + additional_bytes)) & (size - 1)
        needed = align_size + size + additional_bytes

        while head < needed:
            old_capacity = self.capacity
            self.grow_byte_buffer()
            head += self.capacity - old_capacity

        self.head = head
        self.pad(align_size)

    cdef void prepend_soffset_t_relative(self, size_t off) except *:
        cdef size_t off2, offset
        self.prep(SOFFSET.bytewidth, 0)
        offset = self.offset()
        if not (off <= offset):
            raise RuntimeError("Offset arithmetic error.")
        off2 = offset - off + SOFFSET.bytewidth
        self.place_soffset_t(off2)

    cdef void prepend_uoffset_t_relative(self, uint32_t off) except *:
        cdef uint32_t off2, offset
        self.prep(UOFFSET.bytewidth, 0)
        offset = self.offset()

        if not (off <= offset):
            raise RuntimeError("Offset arithmetic error.")

        off2 = offset - off + UOFFSET.bytewidth
        self.place_uoffset_t(off2)

    cdef void place_soffset_t(self, int32_t x):
        self.head -= SOFFSET.bytewidth
        pack(SOFFSET.flag_id, self.buf, self.head, <void*>&x)

    cdef void place_uoffset_t(self, uint32_t x):
        self.head -= UOFFSET.bytewidth
        pack(UOFFSET.flag_id, self.buf, self.head, <void*>&x)

    cdef void place(self, void* x, Flags flags):
        self.head -= flags.bytewidth
        pack(flags.flag_id, self.buf, self.head, x)

    cdef size_t start_vector(
        self,
        size_t elem_size,
        size_t num_elems,
        size_t alignment,
    ) except *:
        self.assert_not_nested()
        self.nested = True
        self.vector_num_elems = num_elems
        self.prep(UOFFSET.bytewidth, elem_size * num_elems)
        self.prep(alignment, elem_size * num_elems)
        return self.offset()

    cdef size_t end_vector(self):
        self.assert_nested()
        self.nested = False
        self.place_uoffset_t(self.vector_num_elems)
        self.vector_num_elems = 0
        return self.offset()

    cdef size_t create_string(self, bytes s) except *:
        cdef size_t payload_len = len(s)
        cdef size_t new_head
        cdef uint8_t zero = 0
        self.assert_not_nested()
        self.nested = True
        self.prep(UOFFSET.bytewidth, (payload_len + 1) * UINT8FLAGS.bytewidth)
        self.place(<void*>&zero, UINT8FLAGS)
        self.head -= payload_len
        memcpy(self.buf + self.head, <const char*>s, payload_len)
        self.vector_num_elems = payload_len
        return self.end_vector()

    cdef size_t create_vector_of_tables(self, list offsets) except *:
        cdef uint32_t idx, count = len(offsets)
        self.start_vector(UOFFSET.bytewidth, count, UOFFSET.bytewidth)

        for idx in range(count - 1, -1, -1):
            self.prepend_uoffset_t_relative(<uint32_t>offsets[idx])

        return self.end_vector()

    cdef void slot(self, size_t slotnum) except *:
        self.assert_nested()
        self.current_vtable[slotnum] = <int>self.offset()

    cdef size_t __finish(
        self,
        uint32_t root_table,
        bint size_prefix,
        bytes file_identifier = b"",
    ):
        cdef uint32_t size, prep_size = UOFFSET.bytewidth
        cdef int idx
        cdef const unsigned char* fid
        cdef uint8_t byte_val

        if file_identifier:
            prep_size += SOFFSET.bytewidth

        if size_prefix:
            prep_size += SOFFSET.bytewidth

        self.prep(self.minalign, prep_size)

        if file_identifier:
            self.prep(UOFFSET.bytewidth, FILE_IDENTIFIER_LENGTH)
            fid = <const unsigned char*>file_identifier

            for idx in range(3, -1, -1):
                byte_val = fid[idx]
                self.place(<void*>&byte_val, UINT8FLAGS)

        self.prepend_uoffset_t_relative(root_table)

        if size_prefix:
            size = self.capacity - self.head
            self.prepend_int32(<int32_t>size)

        self.finished = True
        return self.head

    cdef size_t finish(
        self,
        uint32_t root_table,
        bytes file_identifier = b"",
    ):
        return self.__finish(root_table, False, file_identifier=file_identifier)

    cdef void prepend(self, Flags flags, void* off):
        self.prep(flags.bytewidth, 0)
        self.place(off, flags)

    cdef void prepend_int32(self, int32_t x):
        self.prepend(SOFFSET, <void*>&x)

    cdef void prepend_int64(self, int64_t x):
        self.prepend(INT64FLAGS, <void*>&x)

    cdef void prepend_slot(
        self,
        Flags flags,
        uint32_t o,
        int64_t x,
        int64_t d,
    ) except *:
        if x != d or (self.force_defaults and d != 0):
            self.prepend(flags, <void*>&x)
            self.slot(o)

    cdef void prepend_bool_slot(
        self,
        uint32_t o,
        bint x,
        bint d,
    ) except *:
        self.prepend_slot(BOOLFLAGS, o, <int64_t>x, <int64_t>d)

    cdef void prepend_uint8_slot(
        self,
        uint32_t o,
        uint8_t x,
        uint8_t d,
    ) except *:
        self.prepend_slot(UINT8FLAGS, o, <int64_t>x, <int64_t>d)

    cdef void prepend_int16_slot(
        self,
        uint32_t o,
        int16_t x,
        int16_t d,
    ) except *:
        self.prepend_slot(INT16FLAGS, o, <int64_t>x, <int64_t>d)

    cdef void prepend_int32_slot(
        self,
        uint32_t o,
        int32_t x,
        int32_t d,
    ) except *:
        self.prepend_slot(SOFFSET, o, <int64_t>x, <int64_t>d)

    cdef void prepend_int64_slot(
        self,
        uint32_t o,
        int64_t x,
        int64_t d,
    ) except *:
        self.prepend_slot(INT64FLAGS, o, x, d)

    cdef void prepend_uoffset_relative_slot(
        self,
        uint32_t o,
        uint32_t x,
        uint32_t d,
    ) except *:
        if x != d or self.force_defaults:
            self.prepend_uoffset_t_relative(x)
            self.slot(o)

    cdef void prepend_voffset(self, uint16_t x) except *:
        self.prepend(VOFFSET, <void*>&x)

    cdef uint32_t write_vtable(self):
        cdef:
            uint32_t object_offset
            uint32_t object_size
            uint32_t vtable_bytes
            uint32_t object_start
            uint32_t offset_value
            uint32_t elem
            uint32_t vt2_offset
            int i
            list vt_key = []
            bint trim = True
            int trailing = 0
            tuple vt_key_tuple

        self.prepend_soffset_t_relative(0)
        object_offset = self.offset()
        trim = True

        for i in range(self.vtable_length - 1, -1, -1):
            elem = <uint32_t>self.current_vtable[i]

            if elem == 0:
                if trim:
                    continue
            else:
                elem = object_offset - elem
                trim = False
            vt_key.append(elem)

        object_size = object_offset - <uint32_t>self.object_end
        vt_key.append(object_size)
        vt_key_tuple = tuple(vt_key)
        vt2_offset = self.vtables.get(vt_key_tuple, 0)

        if vt2_offset == 0:
            i = self.vtable_length - 1
            trailing = 0
            trim = True

            while i >= 0:
                elem = <uint32_t>self.current_vtable[i]
                i -= 1

                if elem == 0:
                    if trim:
                        trailing += 1
                        continue
                else:
                    elem = object_offset - elem
                    trim = False

                self.prepend_voffset(<uint16_t>elem)

            self.prepend_voffset(<uint16_t>object_size)
            vtable_bytes = (self.vtable_length - trailing + VTABLE_METADATA_FIELDS) * VOFFSET.bytewidth
            self.prepend_voffset(<uint16_t>vtable_bytes)
            object_start = self.capacity - object_offset
            offset_value = self.offset() - object_offset
            pack(SOFFSET.flag_id, self.buf, object_start, <void*>&offset_value)
            self.vtables[vt_key_tuple] = self.offset()
        else:
            object_start = self.capacity - object_offset
            self.head = object_start
            offset_value = vt2_offset - object_offset
            pack(SOFFSET.flag_id, self.buf, self.head, <void*>&offset_value)

        self.clear_current_vtable()
        self.vtable_length = 0
        return object_offset
