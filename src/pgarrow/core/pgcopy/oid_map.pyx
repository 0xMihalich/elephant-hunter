from libc.stdint cimport int32_t
from libc.stdlib cimport malloc, free
from libc.string cimport memset

from pgarrow.core.pgcopy.nested cimport NestedBufferCollector
from pgarrow.core.postgres_codecs.arrays cimport _array
from pgarrow.core.postgres_codecs.bools cimport _bool
from pgarrow.core.postgres_codecs.chars cimport _bytes, _varbit
from pgarrow.core.postgres_codecs.dates cimport _date
from pgarrow.core.postgres_codecs.floats cimport _float32, _float64
from pgarrow.core.postgres_codecs.geometry cimport _box, _circle, _line, _lseg, _path, _point, _polygon
from pgarrow.core.postgres_codecs.integers cimport _int16, _int32, _int64, _uint32
from pgarrow.core.postgres_codecs.intervals cimport _interval
from pgarrow.core.postgres_codecs.networks cimport _ipaddr, _macaddr, _macaddr8
from pgarrow.core.postgres_codecs.numerics cimport _numeric
from pgarrow.core.postgres_codecs.times cimport _time, _timetz
from pgarrow.core.postgres_codecs.timestamps cimport _timestamp
from pgarrow.core.postgres_codecs.uuids cimport _uuid
from pgarrow.core.postgres_codecs.vectors cimport _vector


cdef io_function* IO_FUNCTION = NULL
cdef size_t MAX_OID = 4096


cdef void _init_io_functions():
    global IO_FUNCTION
    IO_FUNCTION = <io_function*>malloc(MAX_OID * sizeof(io_function))
    memset(IO_FUNCTION, 0, MAX_OID * sizeof(io_function))
    IO_FUNCTION[16] = _bool  # bool
    IO_FUNCTION[17] = _bytes  # bytea
    IO_FUNCTION[18] = _bytes  # char
    IO_FUNCTION[19] = _bytes  # attname
    IO_FUNCTION[20] = _int64  # int8
    IO_FUNCTION[21] = _int16  # int2
    IO_FUNCTION[23] = _int32  # int4
    IO_FUNCTION[25] = _bytes  # text
    IO_FUNCTION[26] = _uint32  # oid
    IO_FUNCTION[114] = _bytes  # json
    IO_FUNCTION[142] = _bytes  # xml
    IO_FUNCTION[143] = _array  # _xml
    IO_FUNCTION[199] = _array  # _json
    IO_FUNCTION[600] = _point  # point
    IO_FUNCTION[601] = _lseg  # lseg
    IO_FUNCTION[602] = _path  # path
    IO_FUNCTION[603] = _box  # box
    IO_FUNCTION[604] = _polygon  # polygon
    IO_FUNCTION[628] = _line  # line
    IO_FUNCTION[629] = _array  # _line
    IO_FUNCTION[650] = _ipaddr  # cidr
    IO_FUNCTION[651] = _array  # _cidr
    IO_FUNCTION[700] = _float32  # float4
    IO_FUNCTION[701] = _float64  # float8
    IO_FUNCTION[718] = _circle  # circle
    IO_FUNCTION[719] = _array  # _circle
    IO_FUNCTION[774] = _macaddr8  # macaddr8
    IO_FUNCTION[775] = _array  # _macaddr8
    IO_FUNCTION[790] = _int64  # money
    IO_FUNCTION[791] = _array  # _money
    IO_FUNCTION[829] = _macaddr  # macaddr
    IO_FUNCTION[869] = _ipaddr  # inet
    IO_FUNCTION[1000] = _array  # _bool
    IO_FUNCTION[1001] = _array  # _bytea
    IO_FUNCTION[1002] = _array  # _char
    IO_FUNCTION[1005] = _array  # _int2
    IO_FUNCTION[1007] = _array  # _int4
    IO_FUNCTION[1009] = _array  # _text
    IO_FUNCTION[1014] = _array  # _bpchar
    IO_FUNCTION[1015] = _array  # _varchar
    IO_FUNCTION[1016] = _array  # _int8
    IO_FUNCTION[1017] = _array  # _point
    IO_FUNCTION[1018] = _array  # _lseg
    IO_FUNCTION[1019] = _array  # _path
    IO_FUNCTION[1020] = _array  # _box
    IO_FUNCTION[1021] = _array  # _float4
    IO_FUNCTION[1022] = _array  # _float8
    IO_FUNCTION[1027] = _array  # _polygon
    IO_FUNCTION[1028] = _array  # _oid
    IO_FUNCTION[1040] = _array  # _macaddr
    IO_FUNCTION[1041] = _array  # _inet
    IO_FUNCTION[1042] = _bytes  # bpchar
    IO_FUNCTION[1043] = _bytes  # varchar
    IO_FUNCTION[1082] = _date  # date
    IO_FUNCTION[1083] = _time  # time
    IO_FUNCTION[1114] = _timestamp  # timestamp
    IO_FUNCTION[1115] = _array  # _timestamp
    IO_FUNCTION[1182] = _array  # _date
    IO_FUNCTION[1183] = _array  # _time
    IO_FUNCTION[1184] = _timestamp  # timestamptz
    IO_FUNCTION[1185] = _array  # _timestamptz
    IO_FUNCTION[1186] = _interval  # interval
    IO_FUNCTION[1187] = _array  # _interval
    IO_FUNCTION[1231] = _array  # _numeric
    IO_FUNCTION[1266] = _timetz  # timetz
    IO_FUNCTION[1270] = _array  # _timetz
    IO_FUNCTION[1560] = _bool  # bit
    IO_FUNCTION[1561] = _array  # _bit
    IO_FUNCTION[1562] = _varbit  # varbit
    IO_FUNCTION[1563] = _array  # _varbit
    IO_FUNCTION[1700] = _numeric  # numeric
    IO_FUNCTION[2950] = _uuid  # uuid
    IO_FUNCTION[2951] = _array  # _uuid
    IO_FUNCTION[3614] = _vector  # tsvector
    IO_FUNCTION[3615] = _vector  # tsquery
    IO_FUNCTION[3643] = _array  # _tsvector
    IO_FUNCTION[3645] = _array  # _tsquery
    IO_FUNCTION[3802] = _bytes  # jsonb
    IO_FUNCTION[3807] = _array  # _jsonb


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
