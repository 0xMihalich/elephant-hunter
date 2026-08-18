from elephant_hunter.core.extractor cimport PGExtractor
from elephant_hunter.core.compress.zstd cimport ZSTDCompressor


cdef class ElephantHunter:
    cdef:
        public list columns
        public object pgcopy
        bint string_uuid
        PGExtractor _extractor
        ZSTDCompressor _zstd
        list _oids
        list _nesting
        int _rows_per_batch
        size_t _total_bytes
        size_t _compressed_bytes
        bytearray _buffer
        object _stream_iterator

    cdef memoryview __calc_size(self, memoryview chunk)
    cdef memoryview __calc_compressed_size(self, memoryview chunk)
    cdef str __string_size(self, size_t size)
    cpdef void close(self)
    cpdef bytes read(self, size_t size)
    cpdef void write(self, object path, bint compressed=*)
