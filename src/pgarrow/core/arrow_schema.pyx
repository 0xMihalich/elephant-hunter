from pgarrow.core.arrowlib.field cimport Type
from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib cimport (
    _date,
    _decimal,
    _fixed_size_binary,
    _floating_point,
    _int,
    _interval,
    _time,
    _timestamp,
    field,
    schema,
)
from pgarrow.core.arrowlib._date cimport DateUnit
from pgarrow.core.arrowlib._floating_point cimport Precision
from pgarrow.core.arrowlib._interval cimport IntervalUnit
from pgarrow.core.arrowlib._time cimport TimeUnit
from pgarrow.core.arrowlib.schema cimport Endianness
from pgarrow.core.arrowlib.message cimport MessageHeader
from pgarrow.core.arrow_map cimport Oid, INTERNAL_TYPE, OID_TYPE
from pgarrow.core.arrow_message cimport create_message


cdef bytes UTC = b"UTC"
cdef bytes ITEM = b"item"
cdef dict START_POINT = {
    Type.Date: 1,
    Type.Decimal: 3,
    Type.FixedSizeBinary: 1,
    Type.FloatingPoint: 1,
    Type.Int: 2,
    Type.Interval: 1,
    Type.Time: 2,
    Type.Timestamp: 2,
}


cdef size_t _build_type(
    Builder builder,
    int type_id,
    int width,
    int precision,
    int scale,
    bint is_signed,
):
    """Build Arrow type."""

    cdef size_t timezone
    cdef int start_point = START_POINT.get(type_id, 0)

    if type_id is Type.Timestamp and is_signed:
        timezone = builder.create_string(UTC)

    builder.start_object(start_point)

    if type_id is Type.Date:
        _date.add_unit(builder, DateUnit.DAY)
    elif type_id is Type.Decimal:
        _decimal.add_precision(builder, precision)
        _decimal.add_scale(builder, scale)
        _decimal.add_bitwidth(builder, width)
    elif type_id is Type.FixedSizeBinary:
        _fixed_size_binary.add_bytewidth(builder, width)
    elif type_id is Type.FloatingPoint:
        _floating_point.add_precision(builder, precision)
    elif type_id is Type.Int:
        _int.add_bitwidth(builder, width)
        _int.add_is_signed(builder, is_signed)
    elif type_id is Type.Interval:
        _interval.add_unit(builder, IntervalUnit.MONTH_DAY_NANO)
    elif type_id is Type.Time:
        _time.add_unit(builder, TimeUnit.MILLISECOND)
        _time.add_bitwidth(builder, width)
    elif type_id is Type.Timestamp:
        _timestamp.add_unit(builder, TimeUnit.MILLISECOND)
        if is_signed:
            _timestamp.add_timezone(builder, timezone)

    return builder.end_object()


cdef size_t _make_offset(
    Builder builder,
    bytes name,
    int type_id,
    size_t type_offset,
    size_t children,
):
    """Make Arrow field."""

    cdef size_t name_offset = builder.create_string(name)
    field.start(builder)
    field.add_name(builder, name_offset)
    field.add_nullable(builder, True)
    field.add_type_type(builder, type_id)
    field.add_type(builder, type_offset)

    if type_id is Type.List:
        field.add_children(builder, children)

    return field.end(builder)


cpdef tuple get_params(int oid, object precision, object scale):
    cdef:
        int width = 0
        int prec = 0
        int sc = 0
        bint is_signed = False

    if oid in (Oid.INT2, Oid.INT4, Oid.INT8, Oid.TIMESTAMPTZ):
        is_signed = True

    if oid == Oid.BIT:
        width = 8
    elif oid in (Oid.INT2, Oid.UUID):
        width = 16
    elif oid in (Oid.INT4, Oid.OID, Oid.TIME, Oid.TIMETZ):
        width = 32
    elif oid in (Oid.INT8, Oid.MONEY):
        width = 64
    elif oid == Oid.NUMERIC:
        width = 128

    if oid == Oid.MONEY:
        prec = 18
        sc = 2
    elif oid == Oid.NUMERIC:
        prec = 38
        sc = 0
    elif oid is Oid.FLOAT4:
        prec = Precision.SINGLE
    elif oid is Oid.FLOAT8:
        prec = Precision.DOUBLE

    if precision is not None:
        prec = <int>precision

    if scale is not None:
        sc = <int>scale

    return width, prec, sc, is_signed


cdef size_t _build_list(Builder builder, int type_id, int width, int prec, int sc, bint is_signed, size_t children):
    cdef size_t type_offset = _build_type(builder, type_id, width, prec, sc, is_signed)
    cdef size_t child_offset = _make_offset(builder, ITEM, type_id, type_offset, children)
    return builder.create_vector_of_tables([child_offset])


cpdef tuple create_type(
    Builder builder,
    int oid,
    object precision,
    object scale,
    object nested,
):
    """Create Arrow type."""

    cdef int child_oid, child_id, type_id = OID_TYPE.get(oid, 0)
    cdef size_t type_offset, child_offset, children = 0
    cdef int width, prec, sc, iter
    cdef bint is_signed

    if type_id is Type.List:
        child_oid = INTERNAL_TYPE.get(oid, 0)
        width, prec, sc, is_signed = get_params(child_oid, precision, scale)
        child_id = OID_TYPE.get(child_oid, 0)
        children = _build_list(builder, child_id, width, prec, sc, is_signed, 0)

        if nested is not None:
            for iter in range(nested - 1):
                children = _build_list(builder, type_id, width, prec, sc, is_signed, children)
    else:
        width, prec, sc, is_signed = get_params(oid, precision, scale)

    type_offset = _build_type(builder, type_id, width, prec, sc, is_signed)
    return type_id, type_offset, children


cpdef bytearray create_schema(list columns):
    cdef object col
    cdef size_t fields_offset, schema_offset, type_offset, children
    cdef int type_id
    cdef list type_offsets = []
    cdef Builder builder = Builder()

    for col in columns:
        type_id, type_offset, children = create_type(builder, col.oid, col.precision, col.scale, col.nested)
        type_offset = _make_offset(builder, col.name.encode("utf-8"), type_id, type_offset, children)
        type_offsets.append(type_offset)

    fields_offset = builder.create_vector_of_tables(type_offsets)
    schema.start(builder)
    schema.add_endianness(builder, Endianness.Little)
    schema.add_fields(builder, fields_offset)
    schema_offset = schema.end(builder)
    return create_message(builder, schema_offset, <size_t>0, MessageHeader.Schema)
