cdef struct NestedColumn:
    int idx
    int nested


cdef struct NestedLevel:
    unsigned char* offsets
    size_t offsets_size
    size_t offsets_capacity
    size_t total_count
    size_t last_value


cdef class NestedBufferCollector:
    cdef:
        NestedColumn* columns
        int num_columns
        NestedLevel*** col_levels
        int* col_level_count
        unsigned char** validity_buffers
        size_t* validity_sizes
        size_t* validity_capacities
        size_t* null_counts
        size_t* row_idx
        size_t* data_size

    cdef void cinit(self, NestedColumn* columns, int num_columns) noexcept nogil
    cdef void _init_column(self, int col_idx) noexcept nogil
    cdef unsigned char* _allocate_buffer(self) noexcept nogil
    cdef void _clear_buffer(self, unsigned char* _buffer, size_t capacity) noexcept nogil
    cdef void _set_default_level_values(self, NestedLevel* lvl) noexcept nogil
    cdef NestedLevel* get_level(self, int col_idx, int level_idx) noexcept nogil
    cdef size_t get_count(self, int col_idx, int level_idx) noexcept nogil
    cdef void clear_level(self, int col_idx, int level_idx) noexcept nogil
    cdef bint has_levels(self, int col_idx) noexcept nogil
    cdef void clear_levels(self) noexcept nogil
    cdef int get_nesting(self, int col_idx) noexcept nogil
    cdef void ensure_capacity(
        self,
        unsigned char** buffer,
        size_t* size,
        size_t* capacity,
        size_t needed,
    ) noexcept nogil
    cdef void clear(self) noexcept nogil
