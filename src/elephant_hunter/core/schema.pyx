from elephant_hunter.core.arrowlib.builder cimport Builder
from elephant_hunter.core.mapping cimport Type, Oid, INTERNAL_TYPE, OID_TYPE, _init_mapping
from elephant_hunter.core.message cimport create_message


cdef bytes UTC = b"UTC"
cdef bytes ITEM = b"item"


cdef int _get_start_point(int type_id):
    if type_id == Type.Date:
        return 1
    elif type_id == Type.Decimal:
        return 3
    elif type_id == Type.FixedSizeBinary:
        return 1
    elif type_id == Type.FloatingPoint:
        return 1
    elif type_id == Type.Int:
        return 2
    elif type_id == Type.Interval:
        return 1
    elif type_id == Type.Time:
        return 2
    elif type_id == Type.Timestamp:
        return 2
    else:
        return 0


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
    cdef int start_point = _get_start_point(type_id)

    if type_id is Type.Timestamp and is_signed:
        timezone = builder.create_string(UTC)

    builder.start_object(start_point)

    if type_id is Type.Date:
        builder.prepend_int16_slot(0, 0, 1)
    elif type_id is Type.Decimal:
        builder.prepend_int32_slot(0, precision, 0)
        builder.prepend_int32_slot(1, scale, 0)
        builder.prepend_int32_slot(2, width, 128)
    elif type_id is Type.FixedSizeBinary:
        builder.prepend_int32_slot(0, width, 0)
    elif type_id is Type.FloatingPoint:
        builder.prepend_int16_slot(0, precision, 0)
    elif type_id is Type.Int:
        builder.prepend_int32_slot(0, width, 0)
        builder.prepend_bool_slot(1, is_signed, 0)
    elif type_id is Type.Interval:
        builder.prepend_int16_slot(0, 2, 0)
    elif type_id is Type.Time:
        builder.prepend_int16_slot(0, 2, 1)
        builder.prepend_int32_slot(1, width, 32)
    elif type_id is Type.Timestamp:
        builder.prepend_int16_slot(0, 2, 0)
        if is_signed:
            builder.prepend_uoffset_relative_slot(1, timezone, 0)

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
    builder.start_object(7)
    builder.prepend_uoffset_relative_slot(0, name_offset, 0)
    builder.prepend_bool_slot(1, True, 0)
    builder.prepend_uint8_slot(2, type_id, 0)
    builder.prepend_uoffset_relative_slot(3, type_offset, 0)

    if type_id is Type.List:
        builder.prepend_uoffset_relative_slot(5, children, 0)

    return builder.end_object()


cdef tuple get_params(int oid, object precision, object scale):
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
        prec = 1
    elif oid is Oid.FLOAT8:
        prec = 2

    if precision is not None:
        prec = <int>precision

    if scale is not None:
        sc = <int>scale

    return width, prec, sc, is_signed


cdef size_t _build_list(
    Builder builder,
    int type_id,
    int width,
    int prec,
    int sc,
    bint is_signed,
    size_t children,
):
    cdef size_t type_offset = _build_type(builder, type_id, width, prec, sc, is_signed)
    cdef size_t child_offset = _make_offset(builder, ITEM, type_id, type_offset, children)
    return builder.create_vector_of_tables([child_offset])


cdef tuple create_type(
    Builder builder,
    int oid,
    object precision,
    object scale,
    object nested,
):
    """Create Arrow type."""

    cdef int child_oid, child_id, type_id = OID_TYPE[oid]
    cdef size_t type_offset, child_offset, children = 0
    cdef int width, prec, sc, iter
    cdef bint is_signed

    if type_id is Type.List:
        child_oid = INTERNAL_TYPE[oid]
        width, prec, sc, is_signed = get_params(child_oid, precision, scale)
        child_id = OID_TYPE[child_oid]
        children = _build_list(builder, child_id, width, prec, sc, is_signed, 0)

        if nested is not None:
            for iter in range(nested - 1):
                children = _build_list(builder, type_id, width, prec, sc, is_signed, children)
    else:
        width, prec, sc, is_signed = get_params(oid, precision, scale)

    type_offset = _build_type(builder, type_id, width, prec, sc, is_signed)
    return type_id, type_offset, children


cdef memoryview create_schema(list columns):
    cdef object col
    cdef size_t fields_offset, schema_offset, type_offset, children
    cdef int type_id
    cdef list type_offsets = []
    cdef Builder builder = Builder()

    _init_mapping()

    for col in columns:
        type_id, type_offset, children = create_type(builder, col.oid, col.precision, col.scale, col.nested)
        type_offset = _make_offset(builder, col.name.encode("utf-8"), type_id, type_offset, children)
        type_offsets.append(type_offset)

    fields_offset = builder.create_vector_of_tables(type_offsets)
    builder.start_object(4)
    builder.prepend_int16_slot(0, 0, 0)
    builder.prepend_uoffset_relative_slot(1, fields_offset, 0)
    schema_offset = builder.end_object()
    return create_message(builder, schema_offset, <size_t>0, 1)
