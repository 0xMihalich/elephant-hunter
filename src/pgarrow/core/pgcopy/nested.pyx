from libc.stdlib cimport malloc, free
from libc.string cimport memset

from pgarrow.core.pgcopy.utils cimport VARIABLE_STEP_SIZE, ensure_buffer_capacity


cdef class NestedBufferCollector:

    def __cinit__(self):
        self.levels = {}

    cdef unsigned char* _allocate_buffer(self):
        cdef unsigned char* _buffer = <unsigned char*>malloc(VARIABLE_STEP_SIZE)
        memset(_buffer, 0, VARIABLE_STEP_SIZE)
        return _buffer

    cdef void add_level(self, int col_idx):
        """Add column nested level."""

        cdef NestedLevel lvl
        lvl.validity = self._allocate_buffer()
        lvl.offsets = self._allocate_buffer()
        lvl.validity_size = 0
        lvl.offsets_size = 0
        lvl.null_count = 0

        if col_idx not in self.levels:
            self.levels[col_idx] = []

        self.levels[col_idx].append(lvl)

    cdef void ensure_capacity(
        self,
        unsigned char** buffer,
        size_t* size,
        size_t* capacity,
        size_t needed,
    ) noexcept nogil:
        ensure_buffer_capacity(buffer, size, capacity, needed)

    def __dealloc__(self):
        cdef:
            list levels
            NestedLevel lvl

        for levels in self.levels.values():
            for lvl in levels:
                if lvl.validity != NULL:
                    free(lvl.validity)

                if lvl.offsets != NULL:
                    free(lvl.offsets)
