from libc.stdint cimport int32_t

from elephant_hunter.core.nested cimport NestedBufferCollector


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

cdef enum Oid:
    _BIT = 1561
    _BOOL = 1000
    _BOX = 1020
    _BPCHAR = 1014
    _BYTEA = 1001
    _CHAR = 1002
    _CIDR = 651
    _CIRCLE = 719
    _DATE = 1182
    _FLOAT4 = 1021
    _FLOAT8 = 1022
    _INET = 1041
    _INT2 = 1005
    _INT4 = 1007
    _INT8 = 1016
    _INTERVAL = 1187
    _JSON = 199
    _JSONB = 3807
    _LINE = 629
    _LSEG = 1018
    _MACADDR = 1040
    _MACADDR8 = 775
    _MONEY = 791
    _NUMERIC = 1231
    _OID = 1028
    _PATH = 1019
    _POINT = 1017
    _POLYGON = 1027
    _TEXT = 1009
    _TIME = 1183
    _TIMESTAMP = 1115
    _TIMESTAMPTZ = 1185
    _TIMETZ = 1270
    _TSQUERY = 3645
    _TSVECTOR = 3643
    _UUID = 2951
    _VARBIT = 1563
    _VARCHAR = 1015
    _XML = 143
    ATTNAME = 19
    BIT = 1560
    BOOL = 16
    BOX = 603
    BPCHAR = 1042
    BYTEA = 17
    CHAR = 18
    CIDR = 650
    CIRCLE = 718
    DATE = 1082
    FLOAT4 = 700
    FLOAT8 = 701
    INET = 869
    INT2 = 21
    INT4 = 23
    INT8 = 20
    INTERVAL = 1186
    JSON = 114
    JSONB = 3802
    LINE = 628
    LSEG = 601
    MACADDR = 829
    MACADDR8 = 774
    MONEY = 790
    NUMERIC = 1700
    OID = 26
    PATH = 602
    POINT = 600
    POLYGON = 604
    TEXT = 25
    TIME = 1083
    TIMESTAMP = 1114
    TIMESTAMPTZ = 1184
    TIMETZ = 1266
    TSQUERY = 3615
    TSVECTOR = 3614
    UUID = 2950
    VARBIT = 1562
    VARCHAR = 1043
    XML = 142


cdef int[4096] OID_TYPE
cdef int[4096] INTERNAL_TYPE
cdef void _init_mapping(bint string_uuid)
cdef size_t item_size(int oid, bint string_uuid) noexcept nogil
cdef bint fixed_size_list(int oid, bint string_uuid) noexcept nogil
ctypedef void (*io_function)(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil
cdef io_function* IO_FUNCTION
cdef size_t MAX_OID
cdef void _init_io_functions(bint string_uuid)
cdef void _cleanup_io_functions()
cdef void convert_by_oid(
    int oid,
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil
