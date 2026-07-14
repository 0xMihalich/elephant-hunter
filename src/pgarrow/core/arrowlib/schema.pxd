from libc.stdint cimport int16_t, int64_t, uint32_t

from pgarrow.core.arrowlib._key_value cimport KeyValue
from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.field cimport Field
from pgarrow.core.arrowlib.table cimport Table


cdef enum Endianness:
    Little = 0
    Big = 1


cdef class Schema:
    cdef Table _tab
    cpdef int16_t endianness(self)
    cpdef Field fields(self, size_t j)
    cpdef uint32_t fields_length(self)
    cpdef bint fields_is_none(self)
    cpdef KeyValue custom_metadata(self, size_t j)
    cpdef uint32_t custom_metadata_length(self)
    cpdef bint custom_metadata_is_none(self)
    cpdef int64_t features(self, size_t j)
    cpdef uint32_t features_length(self)
    cpdef bint features_is_none(self)


cpdef void start(Builder builder)
cpdef void add_endianness(Builder builder, size_t endianness)
cpdef void add_fields(Builder builder, size_t fields)
cpdef size_t start_fields_vector(Builder builder, size_t num_elems)
cpdef size_t create_fields_vector(Builder builder, list data)
cpdef void add_custom_metadata(Builder builder, size_t custom_metadata)
cpdef size_t start_custom_metadata_vector(Builder builder, size_t num_elems)
cpdef size_t create_custom_metadata_vector(Builder builder, list data)
cpdef void add_features(Builder builder, size_t features)
cpdef size_t start_features_vector(Builder builder, size_t num_elems)
cpdef size_t create_features_vector(Builder builder, list data)
cpdef size_t end(Builder builder)
