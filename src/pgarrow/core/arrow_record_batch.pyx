from pgarrow.core.arrow_message cimport create_message
from pgarrow.core.arrowlib cimport record_batch
from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.flags cimport INT64FLAGS
from pgarrow.core.arrowlib.message cimport MessageHeader
from pgarrow.core.pgcopy.extractor cimport PGExtractor
from pgarrow.core.pgcopy.nested cimport NestedLevel


cpdef bytearray create_record_batch(PGExtractor pgcopy_extractor):
    cdef Builder builder = Builder()
    cdef size_t* null_counts = pgcopy_extractor.null_counts
    cdef list offsets = pgcopy_extractor.offsets
    cdef list sizes = pgcopy_extractor.sizes
    cdef size_t body_length = pgcopy_extractor.batch_body_length
    cdef size_t batch_rows = <size_t>pgcopy_extractor.batch_rows
    cdef size_t columns = <size_t>pgcopy_extractor.columns
    cdef size_t num_buffers = <size_t>len(offsets)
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
    record_batch.start(builder)
    record_batch.add_length(builder, batch_rows)
    record_batch.add_nodes(builder, nodes_vector)
    record_batch.add_buffers(builder, buffers_vector)
    record_batch_offset = record_batch.end(builder)
    return create_message(builder, record_batch_offset, body_length, MessageHeader.RecordBatch)
