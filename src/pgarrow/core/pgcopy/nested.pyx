from cython cimport final
from cython.parallel import prange
from libc.stdint cimport int32_t
from libc.stdlib cimport malloc, free
from libc.string cimport memset

from pgarrow.core.pgcopy.utils cimport VARIABLE_STEP_SIZE, ensure_buffer_capacity


@final
cdef class NestedBufferCollector:

    cdef void cinit(self, NestedColumn* columns, int num_columns) noexcept nogil:
        self.columns = columns
        self.num_columns = num_columns
        self.col_levels = <NestedLevel***>malloc(num_columns * sizeof(NestedLevel**))
        self.col_level_count = <int*>malloc(num_columns * sizeof(int))
        self.validity_buffers = <unsigned char**>malloc(num_columns * sizeof(unsigned char*))
        self.validity_sizes = <size_t*>malloc(num_columns * sizeof(size_t))
        self.validity_capacities = <size_t*>malloc(num_columns * sizeof(size_t))
        self.null_counts = <size_t*>malloc(num_columns * sizeof(size_t))
        self.row_idx = <size_t*>malloc(num_columns * sizeof(size_t))
        self.data_size = <size_t*>malloc(num_columns * sizeof(size_t))

        for col_idx in prange(num_columns, nogil=True):
            self.col_levels[col_idx] = NULL
            self.col_level_count[col_idx] = 0
            self.validity_buffers[col_idx] = <unsigned char*>malloc(VARIABLE_STEP_SIZE)
            memset(self.validity_buffers[col_idx], 0, VARIABLE_STEP_SIZE)
            self.validity_sizes[col_idx] = 0
            self.validity_capacities[col_idx] = VARIABLE_STEP_SIZE
            self.null_counts[col_idx] = 0
            self.row_idx[col_idx] = 0
            self.data_size[col_idx] = 0

            if columns[col_idx].nested > 0:
                self._init_column(col_idx)

    cdef void _init_column(self, int col_idx) noexcept nogil:
        """Initialize column with nested levels based on NestedColumn.nested."""

        cdef int i, nesting = self.columns[col_idx].nested
        cdef NestedLevel* lvl

        self.col_levels[col_idx] = <NestedLevel**>malloc((nesting + 1) * sizeof(NestedLevel*))
        self.col_level_count[col_idx] = nesting + 1

        for i in range(nesting + 1):
            lvl = <NestedLevel*>malloc(sizeof(NestedLevel))
            lvl.offsets = self._allocate_buffer()
            lvl.offsets_capacity = VARIABLE_STEP_SIZE
            self._set_default_level_values(lvl)
            self.col_levels[col_idx][i] = lvl

    cdef unsigned char* _allocate_buffer(self) noexcept nogil:
        cdef unsigned char* _buffer = <unsigned char*>malloc(VARIABLE_STEP_SIZE)
        memset(_buffer, 0, VARIABLE_STEP_SIZE)
        return _buffer

    cdef void _clear_buffer(self, unsigned char* _buffer, size_t capacity) noexcept nogil:
        memset(_buffer, 0, capacity)

    cdef void _set_default_level_values(self, NestedLevel* lvl) noexcept nogil:
        lvl.offsets_size = 4
        lvl.total_count = 0
        lvl.last_value = 0

    cdef NestedLevel* get_level(self, int col_idx, int level_idx) noexcept nogil:
        """Get a specific nested level for a column."""

        return self.col_levels[col_idx][level_idx]

    cdef size_t get_count(self, int col_idx, int level_idx) noexcept nogil:
        """Get nested level count for a column."""

        if level_idx >= self.col_level_count[col_idx]:
            return 1

        return self.col_levels[col_idx][level_idx].total_count or 1

    cdef void clear_level(self, int col_idx, int level_idx) noexcept nogil:
        """Clear a specific nested level (memset to 0)."""
        cdef NestedLevel* lvl = self.get_level(col_idx, level_idx)

        if lvl != NULL:
            self._clear_buffer(lvl.offsets, lvl.offsets_capacity)
            self._set_default_level_values(lvl)

    cdef bint has_levels(self, int col_idx) noexcept nogil:
        """Check if column has nested levels."""

        return self.col_level_count[col_idx] > 0

    cdef void clear_levels(self) noexcept nogil:
        """Clear all nested levels buffers (memset to 0)."""

        cdef int col_idx
        cdef int level_idx

        for col_idx in prange(self.num_columns):
            if self.validity_buffers[col_idx] != NULL:
                self._clear_buffer(self.validity_buffers[col_idx], self.validity_capacities[col_idx])
                self.validity_sizes[col_idx] = 0
                self.null_counts[col_idx] = 0
                self.row_idx[col_idx] = 0
                self.data_size[col_idx] = 0

            if self.col_levels[col_idx] != NULL:
                for level_idx in prange(self.col_level_count[col_idx]):
                    self.clear_level(col_idx, level_idx)

    cdef int get_nesting(self, int col_idx) noexcept nogil:
        """Get nesting level for column."""

        if col_idx < self.num_columns:
            return self.columns[col_idx].nested

        return 0

    cdef void ensure_capacity(
        self,
        unsigned char** buffer,
        size_t* size,
        size_t* capacity,
        size_t needed,
    ) noexcept nogil:
        ensure_buffer_capacity(buffer, size, capacity, needed)

    cdef void clear(self) noexcept nogil:
        """Clear all nested levels."""
        cdef:
            int col_idx
            int level_idx
            NestedLevel* lvl

        for col_idx in prange(self.num_columns):
            if self.validity_buffers[col_idx] != NULL:
                free(self.validity_buffers[col_idx])

            if self.col_levels[col_idx] != NULL:
                for level_idx in prange(self.col_level_count[col_idx]):
                    lvl = self.col_levels[col_idx][level_idx]

                    if lvl != NULL:
                        if lvl.offsets != NULL:
                            free(lvl.offsets)

                        free(lvl)

                free(self.col_levels[col_idx])
                self.col_levels[col_idx] = NULL

            self.col_level_count[col_idx] = 0

    def __dealloc__(self):
        self.clear()

        if self.col_levels != NULL:
            free(self.col_levels)

        if self.col_level_count != NULL:
            free(self.col_level_count)

        if self.columns != NULL:
            free(self.columns)

        if self.validity_buffers != NULL:
            free(self.validity_buffers)

        if self.validity_sizes != NULL:
            free(self.validity_sizes)

        if self.validity_capacities != NULL:
            free(self.validity_capacities)

        if self.null_counts != NULL:
            free(self.null_counts)

        if self.row_idx != NULL:
            free(self.row_idx)

        if self.data_size != NULL:
            free(self.data_size)
