from libc.stdint cimport int16_t, int64_t, uint8_t, uint32_t

from pgarrow.core.arrowlib._key_value cimport KeyValue
from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.table cimport Table


cdef enum MessageHeader:
    NONE = 0
    Schema = 1
    DictionaryBatch = 2
    RecordBatch = 3
    Tensor = 4
    SparseTensor = 5


cdef enum MetadataVersion:
    V1 = 0
    V2 = 1
    V3 = 2
    V4 = 3
    V5 = 4


cdef class Message:
    cdef Table _tab
    cpdef int16_t version(self)
    cpdef uint8_t header_type(self)
    cpdef Table header(self)
    cpdef int64_t body_length(self)
    cpdef KeyValue custom_metadata(self, size_t j)
    cpdef uint32_t custom_metadata_length(self)
    cpdef bint custom_metadata_is_none(self)


cpdef void start(Builder builder)
cpdef void add_version(Builder builder, size_t version)
cpdef void add_header_type(Builder builder, size_t header_type)
cpdef void add_header(Builder builder, size_t header)
cpdef void add_body_length(Builder builder, size_t body_length)
cpdef void add_custom_metadata(Builder builder, size_t custom_metadata)
cpdef size_t start_custom_metadata_vector(Builder builder, size_t num_elems)
cpdef size_t create_custom_metadata_vector(Builder builder, list data)
cpdef size_t end(Builder builder)
