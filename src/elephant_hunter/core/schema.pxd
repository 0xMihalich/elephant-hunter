from elephant_hunter.core.arrowlib.builder cimport Builder


cdef size_t _build_type(
    Builder builder,
    int type_id,
    int width,
    int precision,
    int scale,
    bint is_signed,
)
cdef size_t _make_offset(
    Builder builder,
    bytes name,
    int type_id,
    size_t type_offset,
    size_t children,
)
cdef tuple get_params(
    int oid,
    object precision,
    object scale,
    bint string_uuid,
)
cdef size_t _build_list(
    Builder builder,
    int type_id,
    int width,
    int prec,
    int sc,
    bint is_signed,
    size_t children,
)
cdef tuple create_type(
    Builder builder,
    int oid,
    object precision,
    object scale,
    object nested,
    bint string_uuid,
)
cdef memoryview create_schema(list columns, bint string_uuid)
