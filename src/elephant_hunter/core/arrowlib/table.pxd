from libc.stdint cimport uint32_t

from elephant_hunter.core.arrowlib.flags cimport Flags


cdef class Table:
    cdef unsigned char* buf
    cdef uint32_t pos
    cdef uint32_t get(self, Flags flags, uint32_t off) noexcept nogil
    cdef uint32_t offset(self, uint32_t vtable_offset) noexcept nogil
    cdef bytes string(self, uint32_t off)
    cdef void union(self, Table table, uint32_t off) noexcept nogil
    cdef uint32_t indirect(self, uint32_t off) noexcept nogil
    cdef uint32_t vector_len(self, uint32_t off) noexcept nogil
    cdef uint32_t vector(self, uint32_t off) noexcept nogil
