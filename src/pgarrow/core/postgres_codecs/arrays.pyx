from libc.stdint cimport int32_t, uint32_t
from libc.string cimport memcpy
from libc.stdlib cimport malloc, free

from pgarrow.core.pgcopy.io_numbers cimport (
    read_int32,
    write_int32,
    read_uint32,
)
from pgarrow.core.pgcopy.nested cimport NestedBufferCollector
from pgarrow.core.pgcopy.oid_map cimport convert_by_oid


cdef void _write_offsets_level(
    unsigned char** arrow_buffer,
    int32_t* dims,
    int32_t num_dim,
    int32_t current_dim,
    int32_t elem_idx,
    int32_t* element_sizes,
) noexcept nogil:
    """Recursively write offsets for nested lists."""
    cdef int32_t j
    cdef int32_t current_offset = 0
    cdef int32_t child_size = 1
    cdef int32_t k

    if current_dim >= num_dim:
        return

    if current_dim == num_dim - 1:
        write_int32(arrow_buffer, 0)
        for j in range(dims[current_dim]):
            if element_sizes[elem_idx + j] != -1:
                current_offset += element_sizes[elem_idx + j]
            write_int32(arrow_buffer, current_offset)
    else:
        write_int32(arrow_buffer, 0)

        for k in range(current_dim + 1, num_dim):
            child_size *= dims[k]

        for j in range(dims[current_dim]):
            _write_offsets_level(
                arrow_buffer,
                dims,
                num_dim,
                current_dim + 1,
                elem_idx + j * child_size,
                element_sizes
            )


cdef void _array(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Convert multidimensional array from pgcopy to Arrow List."""
    
    cdef uint32_t num_dim
    cdef uint32_t has_null
    cdef int32_t[16] dims
    cdef int32_t total_elements = 1
    cdef int i, oid
    cdef int32_t* element_sizes = NULL
    cdef int32_t total_data_size = 0
    cdef const unsigned char* temp_ptr
    cdef int32_t element_length
    cdef unsigned char* flat_data = NULL
    cdef unsigned char* flat_ptr

    num_dim = read_uint32(pgcopy_buffer)
    has_null = read_uint32(pgcopy_buffer)
    oid = <int>read_uint32(pgcopy_buffer)

    for i in range(num_dim):
        dims[i] = read_uint32(pgcopy_buffer)
        pgcopy_buffer[0] += 4
        total_elements *= dims[i]

    element_sizes = <int32_t*>malloc(total_elements * sizeof(int32_t))
    temp_ptr = pgcopy_buffer[0]

    for i in range(total_elements):
        element_length = read_int32(&temp_ptr)
        element_sizes[i] = element_length
        if element_length != -1:
            total_data_size += element_length

    flat_data = <unsigned char*>malloc(total_data_size)
    flat_ptr = flat_data

    for i in range(total_elements):
        element_length = read_int32(pgcopy_buffer)

        if element_length != -1:
            convert_by_oid(oid, pgcopy_buffer, &flat_ptr, element_length, collector, col_idx)

    _write_offsets_level(arrow_buffer, dims, num_dim, 0, 0, element_sizes)
    memcpy(arrow_buffer[0], flat_data, total_data_size)
    arrow_buffer[0] += total_data_size
    free(flat_data)
    free(element_sizes)
