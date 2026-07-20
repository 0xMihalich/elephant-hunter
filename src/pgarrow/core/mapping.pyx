from libc.stdint cimport int32_t
from libc.stdlib cimport malloc, free
from libc.string cimport memset

from pgarrow.core.nested cimport NestedBufferCollector
from pgarrow.core.pgcodecs.arrays cimport array_codec
from pgarrow.core.pgcodecs.bools cimport bool_codec
from pgarrow.core.pgcodecs.bytes cimport bytes_codec, varbit_codec
from pgarrow.core.pgcodecs.dates cimport date_codec
from pgarrow.core.pgcodecs.floats cimport float32_codec, float64_codec
from pgarrow.core.pgcodecs.geometry cimport box_codec, circle_codec, line_codec, lseg_codec, path_codec, point_codec, polygon_codec
from pgarrow.core.pgcodecs.integers cimport int16_codec, int32_codec, int64_codec, uint32_codec
from pgarrow.core.pgcodecs.intervals cimport interval_codec
from pgarrow.core.pgcodecs.networks cimport ipaddr_codec, macaddr_codec, macaddr8_codec
from pgarrow.core.pgcodecs.numerics cimport numeric_codec
from pgarrow.core.pgcodecs.times cimport time_codec, timetz_codec
from pgarrow.core.pgcodecs.timestamps cimport timestamp_codec
from pgarrow.core.pgcodecs.uuids cimport uuid_codec
from pgarrow.core.pgcodecs.vectors cimport vector_codec


cdef dict OID_TYPE = {
    Oid._BIT: Type.List,
    Oid._BOOL: Type.List,
    Oid._BOX: Type.List,
    Oid._BPCHAR: Type.List,
    Oid._BYTEA: Type.List,
    Oid._CHAR: Type.List,
    Oid._CIDR: Type.List,
    Oid._CIRCLE: Type.List,
    Oid._DATE: Type.List,
    Oid._FLOAT4: Type.List,
    Oid._FLOAT8: Type.List,
    Oid._INET: Type.List,
    Oid._INT2: Type.List,
    Oid._INT4: Type.List,
    Oid._INT8: Type.List,
    Oid._INTERVAL: Type.List,
    Oid._JSON: Type.List,
    Oid._JSONB: Type.List,
    Oid._LINE: Type.List,
    Oid._LSEG: Type.List,
    Oid._MACADDR: Type.List,
    Oid._MACADDR8: Type.List,
    Oid._MONEY: Type.List,
    Oid._NUMERIC: Type.List,
    Oid._OID: Type.List,
    Oid._PATH: Type.List,
    Oid._POINT: Type.List,
    Oid._POLYGON: Type.List,
    Oid._TEXT: Type.List,
    Oid._TIME: Type.List,
    Oid._TIMESTAMP: Type.List,
    Oid._TIMESTAMPTZ: Type.List,
    Oid._TIMETZ: Type.List,
    Oid._TSQUERY: Type.List,
    Oid._TSVECTOR: Type.List,
    Oid._UUID: Type.List,
    Oid._VARBIT: Type.List,
    Oid._VARCHAR: Type.List,
    Oid._XML: Type.List,
    Oid.ATTNAME: Type.Utf8,
    Oid.BIT: Type.Int,
    Oid.BOOL: Type.Bool,
    Oid.BOX: Type.Utf8,
    Oid.BPCHAR: Type.Utf8,
    Oid.BYTEA: Type.Binary,
    Oid.CHAR: Type.Utf8,
    Oid.CIDR: Type.Utf8,
    Oid.CIRCLE: Type.Utf8,
    Oid.DATE: Type.Date,
    Oid.FLOAT4: Type.FloatingPoint,
    Oid.FLOAT8: Type.FloatingPoint,
    Oid.INET: Type.Utf8,
    Oid.INT2: Type.Int,
    Oid.INT4: Type.Int,
    Oid.INT8: Type.Int,
    Oid.INTERVAL: Type.Interval,
    Oid.JSON: Type.Utf8,
    Oid.JSONB: Type.Binary,
    Oid.LINE: Type.Utf8,
    Oid.LSEG: Type.Utf8,
    Oid.MACADDR: Type.Utf8,
    Oid.MACADDR8: Type.Utf8,
    Oid.MONEY: Type.Decimal,
    Oid.NUMERIC: Type.Decimal,
    Oid.OID: Type.Int,
    Oid.PATH: Type.Utf8,
    Oid.POINT: Type.Utf8,
    Oid.POLYGON: Type.Utf8,
    Oid.TEXT: Type.Utf8,
    Oid.TIME: Type.Time,
    Oid.TIMESTAMP: Type.Timestamp,
    Oid.TIMESTAMPTZ: Type.Timestamp,
    Oid.TIMETZ: Type.Time,
    Oid.TSQUERY: Type.Utf8,
    Oid.TSVECTOR: Type.Utf8,
    Oid.UUID: Type.FixedSizeBinary,
    Oid.VARBIT: Type.Utf8,
    Oid.VARCHAR: Type.Utf8,
    Oid.XML: Type.Utf8,
}
cdef dict INTERNAL_TYPE = {
    Oid._BIT: Oid.BIT,
    Oid._BOOL: Oid.BOOL,
    Oid._BOX: Oid.BOX,
    Oid._BPCHAR: Oid.BPCHAR,
    Oid._BYTEA: Oid.BYTEA,
    Oid._CHAR: Oid.CHAR,
    Oid._CIDR: Oid.CIDR,
    Oid._CIRCLE: Oid.CIRCLE,
    Oid._DATE: Oid.DATE,
    Oid._FLOAT4: Oid.FLOAT4,
    Oid._FLOAT8: Oid.FLOAT8,
    Oid._INET: Oid.INET,
    Oid._INT2: Oid.INT2,
    Oid._INT4: Oid.INT4,
    Oid._INT8: Oid.INT8,
    Oid._INTERVAL: Oid.INTERVAL,
    Oid._JSON: Oid.JSON,
    Oid._JSONB: Oid.JSONB,
    Oid._LINE: Oid.LINE,
    Oid._LSEG: Oid.LSEG,
    Oid._MACADDR: Oid.MACADDR,
    Oid._MACADDR8: Oid.MACADDR8,
    Oid._MONEY: Oid.MONEY,
    Oid._NUMERIC: Oid.NUMERIC,
    Oid._OID: Oid.OID,
    Oid._PATH: Oid.PATH,
    Oid._POINT: Oid.POINT,
    Oid._POLYGON: Oid.POLYGON,
    Oid._TEXT: Oid.TEXT,
    Oid._TIME: Oid.TIME,
    Oid._TIMESTAMP: Oid.TIMESTAMP,
    Oid._TIMESTAMPTZ: Oid.TIMESTAMPTZ,
    Oid._TIMETZ: Oid.TIMETZ,
    Oid._TSQUERY: Oid.TSQUERY,
    Oid._TSVECTOR: Oid.TSVECTOR,
    Oid._UUID: Oid.UUID,
    Oid._VARBIT: Oid.VARBIT,
    Oid._VARCHAR: Oid.VARCHAR,
    Oid._XML: Oid.XML,
}


cdef inline size_t item_size(int oid) noexcept nogil:
    if oid in (BIT, BOOL):
        return 1
    if oid == INT2:
        return 2
    if oid in (DATE, FLOAT4, INT4, OID):
        return 4
    if oid in (FLOAT8, INT8, MONEY, TIME, TIMESTAMP, TIMESTAMPTZ, TIMETZ):
        return 8
    if oid in (INTERVAL, NUMERIC, UUID):
        return 16

    return 0


cdef io_function* IO_FUNCTION = NULL
cdef size_t MAX_OID = 4096


cdef void _init_io_functions():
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
    IO_FUNCTION[2950] = uuid_codec  # uuid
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
