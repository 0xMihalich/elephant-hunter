from elephant_hunter.core.arrowlib.builder cimport Builder
from elephant_hunter.core.arrowlib.flags cimport INT64FLAGS
from elephant_hunter.core.message cimport create_message
from elephant_hunter.core.extractor cimport PGExtractor
from elephant_hunter.core.nested cimport NestedLevel


cdef memoryview create_record_batch(PGExtractor pgcopy_extractor):
    cdef Builder builder = Builder()
    cdef size_t* null_counts = pgcopy_extractor.null_counts
    cdef size_t* offsets = pgcopy_extractor.offsets
    cdef size_t* sizes = pgcopy_extractor.sizes
    cdef size_t body_length = pgcopy_extractor.batch_body_length
    cdef size_t batch_rows = <size_t>pgcopy_extractor.batch_rows
    cdef size_t columns = <size_t>pgcopy_extractor.columns
    cdef size_t num_buffers = pgcopy_extractor.offsets_count
    cdef size_t nodes_vector, buffers_vector, record_batch_offset, null_val, size_val, offset_val
    cdef int col_idx, buffer_idx, level_idx, num_nodes = <int>columns
    cdef NestedLevel* lvl

    for col_idx in range(columns):
        if pgcopy_extractor._nested_collector.has_levels(col_idx):
            num_nodes += pgcopy_extractor._nested_collector.columns[col_idx].nested

    builder.start_vector(16, num_nodes, 8)

    for col_idx in range(columns - 1, -1, -1):
        if pgcopy_extractor._nested_collector.has_levels(col_idx):
            for level_idx in range(pgcopy_extractor._nested_collector.columns[col_idx].nested):
                lvl = pgcopy_extractor._nested_collector.get_level(col_idx, level_idx)

                if level_idx == 0:
                    null_val = pgcopy_extractor._nested_collector.null_counts[col_idx]
                else:
                    null_val = 0

                builder.prepend(INT64FLAGS, <void*>&null_val)
                builder.prepend(INT64FLAGS, <void*>&lvl.total_count)

        null_val = null_counts[col_idx]
        builder.prepend(INT64FLAGS, <void*>&null_val)
        builder.prepend(INT64FLAGS, <void*>&batch_rows)

    nodes_vector = builder.end_vector()
    builder.start_vector(16, num_buffers, 8)

    for buffer_idx in range(num_buffers - 1, -1, -1):
        size_val = <size_t>sizes[buffer_idx]
        offset_val = <size_t>offsets[buffer_idx]
        builder.prepend(INT64FLAGS, <void*>&size_val)
        builder.prepend(INT64FLAGS, <void*>&offset_val)

    buffers_vector = builder.end_vector()
    builder.start_object(5)
    builder.prepend_int64_slot(0, batch_rows, 0)
    builder.prepend_uoffset_relative_slot(1, nodes_vector, 0)
    builder.prepend_uoffset_relative_slot(2, buffers_vector, 0)
    record_batch_offset = builder.end_object()
    return create_message(builder, record_batch_offset, body_length, 3)
