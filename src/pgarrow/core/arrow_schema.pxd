from pgarrow.core.arrowlib.builder cimport Builder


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
cpdef tuple get_params(int oid, object precision, object scale)
cdef size_t _build_list(
    Builder builder,
    int type_id,
    int width,
    int prec,
    int sc,
    bint is_signed,
    size_t children,
)
cpdef tuple create_type(
    Builder builder,
    int oid,
    object precision,
    object scale,
    object nested,
)
cpdef bytearray create_schema(list columns)
