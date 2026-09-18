from libc.stdint cimport int16_t, int32_t

from elephant_hunter.core.nested cimport NestedBufferCollector
from elephant_hunter.core.reader cimport Reader


cdef class PGExtractor:
    cdef Reader _reader
    cdef bint finished
    cdef int16_t columns
    cdef size_t rows_per_batch
    cdef size_t batch_body_length
    cdef size_t batch_count
    cdef int32_t rows
    cdef int32_t batch_rows
    cdef int* oids
    cdef int* nesting
    cdef int* fixed_sizes
    cdef size_t* type_sizes
    cdef size_t* sizes
    cdef size_t* offsets
    cdef size_t* null_counts
    cdef size_t sizes_capacity
    cdef size_t offsets_capacity
    cdef size_t sizes_count
    cdef size_t offsets_count
    cdef unsigned char** validity_buffers
    cdef unsigned char** data_buffers
    cdef unsigned char** offset_buffers
    cdef size_t* data_sizes
    cdef size_t* data_capacities
    cdef size_t* validity_sizes
    cdef size_t* offset_sizes
    cdef NestedBufferCollector _nested_collector
    cdef bint string_uuid
    cdef unsigned char* _scratch
    cdef size_t _scratch_cap

    cdef int16_t _extract_int16(self)
    cdef int32_t _extract_int32(self)
    cdef void _clear_buffers(self)
    cdef void _init_buffers(self)
    cdef int32_t read_length(self, int col_idx, int row_idx)
    cdef void reset_buffers(self)
    cdef void compile_batch_buffers(self)
    cdef void set_batch_rows(self, size_t rows_per_batch)
    cdef void close(self)
    cdef size_t _align_to_8(self, size_t offset)
    cdef void _append_size(self, size_t value)
    cdef void _append_offset(self, size_t value)
    cdef void _calc_metadata(self)
    cdef unsigned char* _build_body(self, size_t* body_size) except NULL
    cdef memoryview build_body(self)
