cdef int pack(Type type_, short bit_width) noexcept nogil:
    return (<int>type_ << 2) | bit_width


cdef tuple unpack(int packed_type):
    cdef int bit_width = 1 << (packed_type & 0b11)
    cdef Type type_ = <Type>(packed_type >> 2)
    return (bit_width, type_)


cdef bint is_inline(Type type_) noexcept nogil:
    return type_ <= FLOAT or type_ == BOOL


cdef bint is_typed_vector(Type type_) noexcept nogil:
    return (
        (VECTOR_INT <= type_ <= VECTOR_STRING_DEPRECATED)
        or (type_ == VECTOR_BOOL)
    )


cdef bint is_typed_vector_element_type(Type type_) noexcept nogil:
    return (INT <= type_ <= STRING) or (type_ == BOOL)


cdef Type to_typed_vector_element_type(Type type_):
    if not is_typed_vector(type_):
        raise ValueError("must be typed vector type")

    return <Type>(type_ - VECTOR_INT + INT)


cdef bint is_fixed_typed_vector(Type type_) noexcept nogil:
    return VECTOR_INT2 <= type_ <= VECTOR_FLOAT4


cdef bint is_fixed_typed_vector_element_type(Type type_) noexcept nogil:
    return INT <= type_ <= FLOAT


cdef tuple to_fixed_typed_vector_element_type(Type type_):
    if not is_fixed_typed_vector(type_):
        raise ValueError("must be fixed typed vector type")

    cdef int fixed_type = type_ - VECTOR_INT2
    return <Type>(fixed_type % 3 + INT), fixed_type // 3 + 2


cdef Type to_typed_vector(Type element_type, int fixed_len = 0):
    """Converts element type to corresponding vector type.

    Args:
        element_type: vector element type
        fixed_len: number of elements: 0 for typed vector;
        2, 3, or 4 for fixed typed vector.

    Returns:
        Typed vector type or fixed typed vector type."""

    if fixed_len == 0 and not is_typed_vector_element_type(element_type):
        raise ValueError("must be typed vector element type")

    if fixed_len != 0 and not is_fixed_typed_vector_element_type(element_type):
        raise ValueError("must be fixed typed vector element type")

    cdef int offset = element_type - INT

    if fixed_len == 0:
        return <Type>(offset + VECTOR_INT)

    if fixed_len == 2:
        return <Type>(offset + VECTOR_INT2)

    if fixed_len == 3:
        return <Type>(offset + VECTOR_INT3)

    if fixed_len == 4:
        return <Type>(offset + VECTOR_INT4)

    raise ValueError("unsupported fixed_len: %s" % fixed_len)
