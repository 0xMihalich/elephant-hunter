from libc.stdint cimport int16_t, int32_t

from pgarrow.core.pgcopy.nested cimport NestedBufferCollector
from pgarrow.core.pgcopy.reader cimport Reader


cdef class PGExtractor:
    cdef Reader _reader
    cdef readonly bint finished
    cdef readonly int16_t columns
    cdef readonly size_t rows_per_batch
    cdef readonly size_t batch_body_length
    cdef readonly int32_t rows
    cdef readonly int32_t batch_rows
    cdef readonly list oids
    cdef readonly list nesting
    cdef readonly list type_sizes
    cdef readonly list sizes
    cdef readonly list offsets
    cdef size_t* null_counts
    cdef unsigned char** validity_buffers
    cdef unsigned char** data_buffers
    cdef unsigned char** offset_buffers
    cdef size_t* data_sizes
    cdef size_t* data_capacities
    cdef size_t* validity_sizes
    cdef size_t* offset_sizes
    cdef NestedBufferCollector _nested_collector

    cdef int16_t _extract_int16(self)
    cdef int32_t _extract_int32(self)
    cdef void _clear_buffers(self)
    cdef void _init_buffers(self)
    cdef int32_t read_length(self, int col_idx, int row_idx)
    cdef void reset_buffers(self)
    cpdef void compile_batch_buffers(self)
    cpdef void set_batch_rows(self, size_t rows_per_batch)
    cpdef void close(self)
    cdef size_t _align_to_8(self, size_t offset)
    cdef void _calc_metadata(self)
    cdef unsigned char* _build_body(self, size_t* body_size) except NULL
    cpdef memoryview build_body(self)
