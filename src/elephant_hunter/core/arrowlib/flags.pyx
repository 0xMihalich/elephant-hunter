from cython cimport final
from libc.stdint cimport (
    int8_t,
    int16_t,
    int32_t,
    int64_t,
    uint8_t,
    uint16_t,
    uint32_t,
    uint64_t,
)

from elephant_hunter.core.arrowlib.codecs cimport (
    read_bool,
    read_float32,
    read_float64,
    read_int8,
    read_int16,
    read_int32,
    read_int64,
    read_uint8,
    read_uint16,
    read_uint32,
    read_uint64,
    write_bool,
    write_float32,
    write_float64,
    write_int8,
    write_int16,
    write_int32,
    write_int64,
    write_uint8,
    write_uint16,
    write_uint32,
    write_uint64,
)


@final
cdef class Flags:
    def __init__(self, bytewidth: int, flag_id: int) -> None:
        self.bytewidth = bytewidth
        self.flag_id = flag_id


cdef Flags BOOLFLAGS = Flags(1, BOOL)
cdef Flags FLOAT32FLAGS = Flags(4, FLOAT32)
cdef Flags FLOAT64FLAGS = Flags(8, FLOAT64)
cdef Flags INT8FLAGS = Flags(1, INT8)
cdef Flags INT16FLAGS = Flags(2, INT16)
cdef Flags INT32FLAGS = Flags(4, INT32)
cdef Flags INT64FLAGS = Flags(8, INT64)
cdef Flags UINT8FLAGS = Flags(1, UINT8)
cdef Flags UINT16FLAGS = Flags(2, UINT16)
cdef Flags UINT32FLAGS = Flags(4, UINT32)
cdef Flags UINT64FLAGS = Flags(8, UINT64)
cdef Flags SOFFSET = INT32FLAGS
cdef Flags UOFFSET = UINT32FLAGS
cdef Flags VOFFSET = UINT16FLAGS


cdef inline void unpack(int flag_id, const unsigned char* buf, uint32_t head, void* value) noexcept nogil:
    """Read value from buffer by flag_id into pointer."""

    if flag_id == BOOL:
        (<bint*>value)[0] = read_bool(buf, head)
    elif flag_id == INT8:
        (<int8_t*>value)[0] = read_int8(buf, head)
    elif flag_id == INT16:
        (<int16_t*>value)[0] = read_int16(buf, head)
    elif flag_id == INT32:
        (<int32_t*>value)[0] = read_int32(buf, head)
    elif flag_id == INT64:
        (<int64_t*>value)[0] = read_int64(buf, head)
    elif flag_id == UINT8:
        (<uint8_t*>value)[0] = read_uint8(buf, head)
    elif flag_id == UINT16:
        (<uint16_t*>value)[0] = read_uint16(buf, head)
    elif flag_id == UINT32:
        (<uint32_t*>value)[0] = read_uint32(buf, head)
    elif flag_id == UINT64:
        (<uint64_t*>value)[0] = read_uint64(buf, head)
    elif flag_id == FLOAT32:
        (<float*>value)[0] = read_float32(buf, head)
    elif flag_id == FLOAT64:
        (<double*>value)[0] = read_float64(buf, head)


cdef inline void pack(int flag_id, unsigned char* buf, uint32_t head, void* value) noexcept nogil:
    """Write value to buffer by flag_id using void* pointer."""

    if flag_id == BOOL:
        write_bool(buf, head, (<bint*>value)[0])
    elif flag_id == INT8:
        write_int8(buf, head, (<int8_t*>value)[0])
    elif flag_id == INT16:
        write_int16(buf, head, (<int16_t*>value)[0])
    elif flag_id == INT32:
        write_int32(buf, head, (<int32_t*>value)[0])
    elif flag_id == INT64:
        write_int64(buf, head, (<int64_t*>value)[0])
    elif flag_id == UINT8:
        write_uint8(buf, head, (<uint8_t*>value)[0])
    elif flag_id == UINT16:
        write_uint16(buf, head, (<uint16_t*>value)[0])
    elif flag_id == UINT32:
        write_uint32(buf, head, (<uint32_t*>value)[0])
    elif flag_id == UINT64:
        write_uint64(buf, head, (<uint64_t*>value)[0])
    elif flag_id == FLOAT32:
        write_float32(buf, head, (<float*>value)[0])
    elif flag_id == FLOAT64:
        write_float64(buf, head, (<double*>value)[0])
