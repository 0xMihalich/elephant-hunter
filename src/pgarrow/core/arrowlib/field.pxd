from libc.stdint cimport uint8_t, uint32_t

from pgarrow.core.arrowlib._key_value cimport KeyValue
from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.table cimport Table


cdef enum Type:
    NONE = 0
    Null = 1
    Int = 2
    FloatingPoint = 3
    Binary = 4
    Utf8 = 5
    Bool = 6
    Decimal = 7
    Date = 8
    Time = 9
    Timestamp = 10
    Interval = 11
    List = 12
    Struct_ = 13
    Union = 14
    FixedSizeBinary = 15
    FixedSizeList = 16
    Map = 17
    Duration = 18
    LargeBinary = 19
    LargeUtf8 = 20
    LargeList = 21
    RunEndEncoded = 22
    BinaryView = 23
    Utf8View = 24
    ListView = 25
    LargeListView = 26


cdef class Field:
    cdef Table _tab
    cpdef bytes name(self)
    cpdef bint nullable(self)
    cpdef uint8_t type_type(self)
    cpdef Table type(self)
    cpdef Field children(self, size_t j)
    cpdef uint32_t children_length(self)
    cpdef bint children_is_none(self)
    cpdef KeyValue custom_metadata(self, size_t j)
    cpdef uint32_t custom_metadata_length(self)
    cpdef bint custom_metadata_is_none(self)


cpdef void start(Builder builder)
cpdef void add_name(Builder builder, size_t name)
cpdef void add_nullable(Builder builder, bint nullable)
cpdef void add_type_type(Builder builder, size_t type_type)
cpdef void add_type(Builder builder, size_t type)
cpdef void add_children(Builder builder, size_t children)
cpdef size_t start_children_vector(Builder builder, size_t num_elems)
cpdef size_t create_children_vector(Builder builder, list data)
cpdef void add_custom_metadata(Builder builder, size_t custom_metadata)
cpdef size_t start_custom_metadata_vector(Builder builder, size_t num_elems)
cpdef size_t create_custom_metadata_vector(Builder builder, list data)
cpdef size_t end(Builder builder)
