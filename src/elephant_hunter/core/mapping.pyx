from libc.stdint cimport int32_t
from libc.stdlib cimport malloc, free
from libc.string cimport memset

from elephant_hunter.core.nested cimport NestedBufferCollector
from elephant_hunter.core.pgcodecs.arrays cimport array_codec
from elephant_hunter.core.pgcodecs.bools cimport bool_codec
from elephant_hunter.core.pgcodecs.bytes cimport bytes_codec, varbit_codec
from elephant_hunter.core.pgcodecs.dates cimport date_codec
from elephant_hunter.core.pgcodecs.floats cimport float32_codec, float64_codec
from elephant_hunter.core.pgcodecs.geometry cimport box_codec, circle_codec, line_codec, lseg_codec, path_codec, point_codec, polygon_codec
from elephant_hunter.core.pgcodecs.integers cimport int16_codec, int32_codec, int64_codec, uint32_codec
from elephant_hunter.core.pgcodecs.intervals cimport interval_codec
from elephant_hunter.core.pgcodecs.networks cimport ipaddr_codec, macaddr_codec, macaddr8_codec
from elephant_hunter.core.pgcodecs.numerics cimport numeric_codec
from elephant_hunter.core.pgcodecs.times cimport time_codec, timetz_codec
from elephant_hunter.core.pgcodecs.timestamps cimport timestamp_codec
from elephant_hunter.core.pgcodecs.uuids cimport uuid_codec, uuid_string_codec
from elephant_hunter.core.pgcodecs.vectors cimport vector_codec


cdef size_t MAX_OID = 4096
cdef int[4096] OID_TYPE
cdef int[4096] INTERNAL_TYPE


cdef void _init_mapping(bint string_uuid):
    cdef int i

    for i in range(MAX_OID):
        OID_TYPE[i] = 0
        INTERNAL_TYPE[i] = 0

    OID_TYPE[<int>Oid._BIT] = Type.List
    OID_TYPE[<int>Oid._BOOL] = Type.List
    OID_TYPE[<int>Oid._BOX] = Type.List
    OID_TYPE[<int>Oid._BPCHAR] = Type.List
    OID_TYPE[<int>Oid._BYTEA] = Type.List
    OID_TYPE[<int>Oid._CHAR] = Type.List
    OID_TYPE[<int>Oid._CIDR] = Type.List
    OID_TYPE[<int>Oid._CIRCLE] = Type.List
    OID_TYPE[<int>Oid._DATE] = Type.List
    OID_TYPE[<int>Oid._FLOAT4] = Type.List
    OID_TYPE[<int>Oid._FLOAT8] = Type.List
    OID_TYPE[<int>Oid._INET] = Type.List
    OID_TYPE[<int>Oid._INT2] = Type.List
    OID_TYPE[<int>Oid._INT4] = Type.List
    OID_TYPE[<int>Oid._INT8] = Type.List
    OID_TYPE[<int>Oid._INTERVAL] = Type.List
    OID_TYPE[<int>Oid._JSON] = Type.List
    OID_TYPE[<int>Oid._JSONB] = Type.List
    OID_TYPE[<int>Oid._LINE] = Type.List
    OID_TYPE[<int>Oid._LSEG] = Type.List
    OID_TYPE[<int>Oid._MACADDR] = Type.List
    OID_TYPE[<int>Oid._MACADDR8] = Type.List
    OID_TYPE[<int>Oid._MONEY] = Type.List
    OID_TYPE[<int>Oid._NUMERIC] = Type.List
    OID_TYPE[<int>Oid._OID] = Type.List
    OID_TYPE[<int>Oid._PATH] = Type.List
    OID_TYPE[<int>Oid._POINT] = Type.List
    OID_TYPE[<int>Oid._POLYGON] = Type.List
    OID_TYPE[<int>Oid._TEXT] = Type.List
    OID_TYPE[<int>Oid._TIME] = Type.List
    OID_TYPE[<int>Oid._TIMESTAMP] = Type.List
    OID_TYPE[<int>Oid._TIMESTAMPTZ] = Type.List
    OID_TYPE[<int>Oid._TIMETZ] = Type.List
    OID_TYPE[<int>Oid._TSQUERY] = Type.List
    OID_TYPE[<int>Oid._TSVECTOR] = Type.List
    OID_TYPE[<int>Oid._UUID] = Type.List
    OID_TYPE[<int>Oid._VARBIT] = Type.List
    OID_TYPE[<int>Oid._VARCHAR] = Type.List
    OID_TYPE[<int>Oid._XML] = Type.List
    OID_TYPE[<int>Oid.ATTNAME] = Type.Utf8
    OID_TYPE[<int>Oid.BIT] = Type.Int
    OID_TYPE[<int>Oid.BOOL] = Type.Bool
    OID_TYPE[<int>Oid.BOX] = Type.Utf8
    OID_TYPE[<int>Oid.BPCHAR] = Type.Utf8
    OID_TYPE[<int>Oid.BYTEA] = Type.Binary
    OID_TYPE[<int>Oid.CHAR] = Type.Utf8
    OID_TYPE[<int>Oid.CIDR] = Type.Utf8
    OID_TYPE[<int>Oid.CIRCLE] = Type.Utf8
    OID_TYPE[<int>Oid.DATE] = Type.Date
    OID_TYPE[<int>Oid.FLOAT4] = Type.FloatingPoint
    OID_TYPE[<int>Oid.FLOAT8] = Type.FloatingPoint
    OID_TYPE[<int>Oid.INET] = Type.Utf8
    OID_TYPE[<int>Oid.INT2] = Type.Int
    OID_TYPE[<int>Oid.INT4] = Type.Int
    OID_TYPE[<int>Oid.INT8] = Type.Int
    OID_TYPE[<int>Oid.INTERVAL] = Type.Interval
    OID_TYPE[<int>Oid.JSON] = Type.Utf8
    OID_TYPE[<int>Oid.JSONB] = Type.Binary
    OID_TYPE[<int>Oid.LINE] = Type.Utf8
    OID_TYPE[<int>Oid.LSEG] = Type.Utf8
    OID_TYPE[<int>Oid.MACADDR] = Type.Utf8
    OID_TYPE[<int>Oid.MACADDR8] = Type.Utf8
    OID_TYPE[<int>Oid.MONEY] = Type.Decimal
    OID_TYPE[<int>Oid.NUMERIC] = Type.Decimal
    OID_TYPE[<int>Oid.OID] = Type.Int
    OID_TYPE[<int>Oid.PATH] = Type.Utf8
    OID_TYPE[<int>Oid.POINT] = Type.Utf8
    OID_TYPE[<int>Oid.POLYGON] = Type.Utf8
    OID_TYPE[<int>Oid.TEXT] = Type.Utf8
    OID_TYPE[<int>Oid.TIME] = Type.Time
    OID_TYPE[<int>Oid.TIMESTAMP] = Type.Timestamp
    OID_TYPE[<int>Oid.TIMESTAMPTZ] = Type.Timestamp
    OID_TYPE[<int>Oid.TIMETZ] = Type.Time
    OID_TYPE[<int>Oid.TSQUERY] = Type.Utf8
    OID_TYPE[<int>Oid.TSVECTOR] = Type.Utf8

    if string_uuid is True:
        OID_TYPE[<int>Oid.UUID] = Type.Utf8
    else:
        OID_TYPE[<int>Oid.UUID] = Type.FixedSizeBinary

    OID_TYPE[<int>Oid.VARBIT] = Type.Utf8
    OID_TYPE[<int>Oid.VARCHAR] = Type.Utf8
    OID_TYPE[<int>Oid.XML] = Type.Utf8

    INTERNAL_TYPE[<int>Oid._BIT] = Oid.BIT
    INTERNAL_TYPE[<int>Oid._BOOL] = Oid.BOOL
    INTERNAL_TYPE[<int>Oid._BOX] = Oid.BOX
    INTERNAL_TYPE[<int>Oid._BPCHAR] = Oid.BPCHAR
    INTERNAL_TYPE[<int>Oid._BYTEA] = Oid.BYTEA
    INTERNAL_TYPE[<int>Oid._CHAR] = Oid.CHAR
    INTERNAL_TYPE[<int>Oid._CIDR] = Oid.CIDR
    INTERNAL_TYPE[<int>Oid._CIRCLE] = Oid.CIRCLE
    INTERNAL_TYPE[<int>Oid._DATE] = Oid.DATE
    INTERNAL_TYPE[<int>Oid._FLOAT4] = Oid.FLOAT4
    INTERNAL_TYPE[<int>Oid._FLOAT8] = Oid.FLOAT8
    INTERNAL_TYPE[<int>Oid._INET] = Oid.INET
    INTERNAL_TYPE[<int>Oid._INT2] = Oid.INT2
    INTERNAL_TYPE[<int>Oid._INT4] = Oid.INT4
    INTERNAL_TYPE[<int>Oid._INT8] = Oid.INT8
    INTERNAL_TYPE[<int>Oid._INTERVAL] = Oid.INTERVAL
    INTERNAL_TYPE[<int>Oid._JSON] = Oid.JSON
    INTERNAL_TYPE[<int>Oid._JSONB] = Oid.JSONB
    INTERNAL_TYPE[<int>Oid._LINE] = Oid.LINE
    INTERNAL_TYPE[<int>Oid._LSEG] = Oid.LSEG
    INTERNAL_TYPE[<int>Oid._MACADDR] = Oid.MACADDR
    INTERNAL_TYPE[<int>Oid._MACADDR8] = Oid.MACADDR8
    INTERNAL_TYPE[<int>Oid._MONEY] = Oid.MONEY
    INTERNAL_TYPE[<int>Oid._NUMERIC] = Oid.NUMERIC
    INTERNAL_TYPE[<int>Oid._OID] = Oid.OID
    INTERNAL_TYPE[<int>Oid._PATH] = Oid.PATH
    INTERNAL_TYPE[<int>Oid._POINT] = Oid.POINT
    INTERNAL_TYPE[<int>Oid._POLYGON] = Oid.POLYGON
    INTERNAL_TYPE[<int>Oid._TEXT] = Oid.TEXT
    INTERNAL_TYPE[<int>Oid._TIME] = Oid.TIME
    INTERNAL_TYPE[<int>Oid._TIMESTAMP] = Oid.TIMESTAMP
    INTERNAL_TYPE[<int>Oid._TIMESTAMPTZ] = Oid.TIMESTAMPTZ
    INTERNAL_TYPE[<int>Oid._TIMETZ] = Oid.TIMETZ
    INTERNAL_TYPE[<int>Oid._TSQUERY] = Oid.TSQUERY
    INTERNAL_TYPE[<int>Oid._TSVECTOR] = Oid.TSVECTOR
    INTERNAL_TYPE[<int>Oid._UUID] = Oid.UUID
    INTERNAL_TYPE[<int>Oid._VARBIT] = Oid.VARBIT
    INTERNAL_TYPE[<int>Oid._VARCHAR] = Oid.VARCHAR
    INTERNAL_TYPE[<int>Oid._XML] = Oid.XML


cdef inline size_t item_size(int oid, bint string_uuid) noexcept nogil:
    if oid in (BIT, BOOL):
        return 1
    if oid == INT2:
        return 2
    if oid in (DATE, FLOAT4, INT4, OID):
        return 4
    if oid in (FLOAT8, INT8, MONEY, TIME, TIMESTAMP, TIMESTAMPTZ, TIMETZ):
        return 8
    if oid in (INTERVAL, NUMERIC):
        return 16
    if oid == UUID and not string_uuid:
        return 16

    return 0


cdef inline bint fixed_size_list(int oid, bint string_uuid) noexcept nogil:
    if oid in (
        Oid._BIT,
        Oid._BOOL,
        Oid._DATE,
        Oid._FLOAT4,
        Oid._FLOAT8,
        Oid._INT2,
        Oid._INT4,
        Oid._INT8,
        Oid._INTERVAL,
        Oid._MONEY,
        Oid._NUMERIC,
        Oid._OID,
        Oid._TIME,
        Oid._TIMESTAMP,
        Oid._TIMESTAMPTZ,
        Oid._TIMETZ,
    ):
        return True

    if oid == Oid._UUID and not string_uuid:
        return True

    return False


cdef io_function* IO_FUNCTION = NULL

cdef void _init_io_functions(bint string_uuid):
    global IO_FUNCTION
    IO_FUNCTION = <io_function*>malloc(MAX_OID * sizeof(io_function))
    memset(IO_FUNCTION, 0, MAX_OID * sizeof(io_function))
    IO_FUNCTION[16] = bool_codec  # bool
    IO_FUNCTION[17] = bytes_codec  # bytea
    IO_FUNCTION[18] = bytes_codec  # char
    IO_FUNCTION[19] = bytes_codec  # attname
    IO_FUNCTION[20] = int64_codec  # int8
    IO_FUNCTION[21] = int16_codec  # int2
    IO_FUNCTION[23] = int32_codec  # int4
    IO_FUNCTION[25] = bytes_codec  # text
    IO_FUNCTION[26] = uint32_codec  # oid
    IO_FUNCTION[114] = bytes_codec  # json
    IO_FUNCTION[142] = bytes_codec  # xml
    IO_FUNCTION[143] = array_codec  # _xml
    IO_FUNCTION[199] = array_codec  # _json
    IO_FUNCTION[600] = point_codec  # point
    IO_FUNCTION[601] = lseg_codec  # lseg
    IO_FUNCTION[602] = path_codec  # path
    IO_FUNCTION[603] = box_codec  # box
    IO_FUNCTION[604] = polygon_codec  # polygon
    IO_FUNCTION[628] = line_codec  # line
    IO_FUNCTION[629] = array_codec  # _line
    IO_FUNCTION[650] = ipaddr_codec  # cidr
    IO_FUNCTION[651] = array_codec  # _cidr
    IO_FUNCTION[700] = float32_codec  # float4
    IO_FUNCTION[701] = float64_codec  # float8
    IO_FUNCTION[718] = circle_codec  # circle
    IO_FUNCTION[719] = array_codec  # _circle
    IO_FUNCTION[774] = macaddr8_codec  # macaddr8
    IO_FUNCTION[775] = array_codec  # _macaddr8
    IO_FUNCTION[790] = int64_codec  # money
    IO_FUNCTION[791] = array_codec  # _money
    IO_FUNCTION[829] = macaddr_codec  # macaddr
    IO_FUNCTION[869] = ipaddr_codec  # inet
    IO_FUNCTION[1000] = array_codec  # _bool
    IO_FUNCTION[1001] = array_codec  # _bytea
    IO_FUNCTION[1002] = array_codec  # _char
    IO_FUNCTION[1005] = array_codec  # _int2
    IO_FUNCTION[1007] = array_codec  # _int4
    IO_FUNCTION[1009] = array_codec  # _text
    IO_FUNCTION[1014] = array_codec  # _bpchar
    IO_FUNCTION[1015] = array_codec  # _varchar
    IO_FUNCTION[1016] = array_codec  # _int8
    IO_FUNCTION[1017] = array_codec  # _point
    IO_FUNCTION[1018] = array_codec  # _lseg
    IO_FUNCTION[1019] = array_codec  # _path
    IO_FUNCTION[1020] = array_codec  # _box
    IO_FUNCTION[1021] = array_codec  # _float4
    IO_FUNCTION[1022] = array_codec  # _float8
    IO_FUNCTION[1027] = array_codec  # _polygon
    IO_FUNCTION[1028] = array_codec  # _oid
    IO_FUNCTION[1040] = array_codec  # _macaddr
    IO_FUNCTION[1041] = array_codec  # _inet
    IO_FUNCTION[1042] = bytes_codec  # bpchar
    IO_FUNCTION[1043] = bytes_codec  # varchar
    IO_FUNCTION[1082] = date_codec  # date
    IO_FUNCTION[1083] = time_codec  # time
    IO_FUNCTION[1114] = timestamp_codec  # timestamp
    IO_FUNCTION[1115] = array_codec  # _timestamp
    IO_FUNCTION[1182] = array_codec  # _date
    IO_FUNCTION[1183] = array_codec  # _time
    IO_FUNCTION[1184] = timestamp_codec  # timestamptz
    IO_FUNCTION[1185] = array_codec  # _timestamptz
    IO_FUNCTION[1186] = interval_codec  # interval
    IO_FUNCTION[1187] = array_codec  # _interval
    IO_FUNCTION[1231] = array_codec  # _numeric
    IO_FUNCTION[1266] = timetz_codec  # timetz
    IO_FUNCTION[1270] = array_codec  # _timetz
    IO_FUNCTION[1560] = bool_codec  # bit
    IO_FUNCTION[1561] = array_codec  # _bit
    IO_FUNCTION[1562] = varbit_codec  # varbit
    IO_FUNCTION[1563] = array_codec  # _varbit
    IO_FUNCTION[1700] = numeric_codec  # numeric

    if string_uuid is True:  # uuid
        IO_FUNCTION[2950] = uuid_string_codec
    else:
        IO_FUNCTION[2950] = uuid_codec

    IO_FUNCTION[2951] = array_codec  # _uuid
    IO_FUNCTION[3614] = vector_codec  # tsvector
    IO_FUNCTION[3615] = vector_codec  # tsquery
    IO_FUNCTION[3643] = array_codec  # _tsvector
    IO_FUNCTION[3645] = array_codec  # _tsquery
    IO_FUNCTION[3802] = bytes_codec  # jsonb
    IO_FUNCTION[3807] = array_codec  # _jsonb


cdef void _cleanup_io_functions():
    global IO_FUNCTION
    if IO_FUNCTION != NULL:
        free(IO_FUNCTION)
        IO_FUNCTION = NULL


cdef inline void convert_by_oid(
    int oid,
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    if IO_FUNCTION[oid] != NULL:
        IO_FUNCTION[oid](pgcopy_buffer, arrow_buffer, length, collector, col_idx)
