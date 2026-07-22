from libc.stdint cimport (
    int16_t,
    int32_t,
    int64_t,
    uint8_t,
    uint16_t,
    uint32_t,
)

from elephant_hunter.core.arrowlib.flags cimport Flags


cdef class Builder:
    cdef unsigned char* buf
    cdef int* current_vtable
    cdef size_t head
    cdef size_t capacity
    cdef size_t minalign
    cdef size_t object_end
    cdef size_t vector_num_elems
    cdef size_t vtable_length
    cdef dict vtables
    cdef bint nested
    cdef bint force_defaults
    cdef bint finished

    cdef void clear(self)
    cdef void clear_current_vtable(self) except *
    cdef void assert_nested(self) except *
    cdef void assert_not_nested(self) except *
    cdef void assert_struct_is_inline(self, int obj) except *
    cdef void assert_not_finished(self) except *
    cdef size_t offset(self)
    cdef memoryview output(self) except *
    cdef void start_object(self, int numfields) except *
    cdef int end_object(self) except *
    cdef void pad(self, int n) noexcept
    cdef void grow_byte_buffer(self) except *
    cdef void prep(self, size_t size, size_t additional_bytes) except *
    cdef void prepend_soffset_t_relative(self, size_t off) except *
    cdef void prepend_uoffset_t_relative(self, uint32_t off) except *
    cdef void place_soffset_t(self, int32_t x)
    cdef void place_uoffset_t(self, uint32_t x)
    cdef void place(self, void* x, Flags flags)
    cdef size_t start_vector(
        self,
        size_t elem_size,
        size_t num_elems,
        size_t alignment,
    ) except *
    cdef size_t end_vector(self)
    cdef size_t create_string(self, bytes s) except *
    cdef size_t create_vector_of_tables(self, list offsets) except *
    cdef void slot(self, size_t slotnum) except *
    cdef size_t __finish(
        self,
        uint32_t root_table,
        bint size_prefix,
        bytes file_identifier=*,
    )
    cdef size_t finish(
        self,
        uint32_t root_table,
        bytes file_identifier=*,
    )
    cdef void prepend(self, Flags flags, void* off)
    cdef void prepend_int32(self, int32_t x)
    cdef void prepend_int64(self, int64_t x)
    cdef void prepend_slot(
        self,
        Flags flags,
        uint32_t o,
        int64_t x,
        int64_t d,
    ) except *
    cdef void prepend_bool_slot(
        self,
        uint32_t o,
        bint x,
        bint d,
    ) except *
    cdef void prepend_uint8_slot(
        self,
        uint32_t o,
        uint8_t x,
        uint8_t d,
    ) except *
    cdef void prepend_int16_slot(
        self,
        uint32_t o,
        int16_t x,
        int16_t d,
    ) except *
    cdef void prepend_int32_slot(
        self,
        uint32_t o,
        int32_t x,
        int32_t d,
    ) except *
    cdef void prepend_int64_slot(
        self,
        uint32_t o,
        int64_t x,
        int64_t d,
    ) except *
    cdef void prepend_uoffset_relative_slot(
        self,
        uint32_t o,
        uint32_t x,
        uint32_t d,
    ) except *
    cdef void prepend_voffset(self, uint16_t x) except *
    cdef uint32_t write_vtable(self) except *
