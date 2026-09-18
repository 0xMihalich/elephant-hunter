from libc.stdint cimport int32_t

from elephant_hunter.core.pgcodecs.io cimport read_int32, write_int32
from elephant_hunter.core.nested cimport NestedBufferCollector, NestedLevel
from elephant_hunter.core.mapping cimport convert_by_oid
from elephant_hunter.core.utils cimport set_validity_bit


cdef inline void _prepare_level(
    NestedBufferCollector collector,
    int col_idx,
    int level_idx,
    NestedLevel** lvl,
    unsigned char** offset_ptr,
    size_t total_elements,
) noexcept nogil:
    cdef size_t needed = (total_elements + 1) * sizeof(int32_t)
    lvl[0] = collector.get_level(col_idx, level_idx)
    collector.ensure_capacity(
        &lvl[0].offsets,
        &lvl[0].offsets_size,
        &lvl[0].offsets_capacity,
        needed
    )
    offset_ptr[0] = lvl[0].offsets + lvl[0].offsets_size


cdef inline int32_t _read_length(
    NestedBufferCollector collector,
    int col_idx,
    const unsigned char** pgcopy_buffer,
) noexcept nogil:
    """Read length and set validity bit."""

    cdef int32_t length = read_int32(pgcopy_buffer)
    return set_validity_bit(
        collector.validity_buffers[col_idx],
        &collector.null_counts[col_idx],
        length,
        collector.row_idx[col_idx],
    )


cdef void array_codec(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Convert multidimensional array from pgcopy to Arrow List."""

    cdef:
        int i, j, num_dim, oid, level_count
        size_t validity_needed, total_count, total_elements = 1
        int32_t element_length
        NestedLevel* lvl
        unsigned char* offset_ptr
        unsigned char* arrow_before

    level_count = collector.col_level_count[col_idx]
    num_dim = <int>read_int32(pgcopy_buffer)
    read_int32(pgcopy_buffer)
    oid = <int>read_int32(pgcopy_buffer)

    for i in range(num_dim):
        total_count = <size_t>read_int32(pgcopy_buffer)
        read_int32(pgcopy_buffer)
        _prepare_level(collector, col_idx, num_dim - i, &lvl, &offset_ptr, total_count)
        total_elements *= total_count

        for j in range(collector.get_count(col_idx, num_dim - i + 1)):
            lvl.last_value += total_count
            write_int32(&offset_ptr, <int32_t>lvl.last_value)
            lvl.offsets_size += 4

        lvl.total_count += total_count

    validity_needed = (total_elements + 7) // 8
    collector.ensure_capacity(
        &collector.validity_buffers[col_idx],
        &collector.validity_sizes[col_idx],
        &collector.validity_capacities[col_idx],
        validity_needed
    )
    collector.validity_sizes[col_idx] += validity_needed
    _prepare_level(collector, col_idx, 0, &lvl, &offset_ptr, total_elements)

    for i in range(total_elements):
        element_length = _read_length(collector, col_idx, pgcopy_buffer)

        if element_length > 0:
            arrow_before = arrow_buffer[0]
            convert_by_oid(oid, pgcopy_buffer, arrow_buffer, element_length, collector, col_idx)
            collector.data_size[col_idx] += <size_t>(arrow_buffer[0] - arrow_before)

        write_int32(&offset_ptr, <int32_t>collector.data_size[col_idx])
        collector.row_idx[col_idx] += 1

    lvl.offsets_size += total_elements * sizeof(int32_t)
    lvl.total_count += total_elements
