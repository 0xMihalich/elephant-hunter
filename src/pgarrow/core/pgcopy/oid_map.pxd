from libc.stdint cimport int32_t

from pgarrow.core.pgcopy.nested cimport NestedBufferCollector


ctypedef void (*io_function)(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil

cdef io_function* IO_FUNCTION
cdef size_t MAX_OID

cdef void _init_io_functions()
cdef void _cleanup_io_functions()
cdef void convert_by_oid(
    int oid,
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil
