from libc.stdint cimport uint32_t


cdef enum FlagType:
    BOOL
    FLOAT32
    FLOAT64
    INT8
    INT16
    INT32
    INT64
    UINT8
    UINT16
    UINT32
    UINT64


cdef class Flags:
    cdef readonly short bytewidth
    cdef readonly int flag_id


cdef Flags BOOLFLAGS
cdef Flags FLOAT32FLAGS
cdef Flags FLOAT64FLAGS
cdef Flags INT8FLAGS
cdef Flags INT16FLAGS
cdef Flags INT32FLAGS
cdef Flags INT64FLAGS
cdef Flags UINT8FLAGS
cdef Flags UINT16FLAGS
cdef Flags UINT32FLAGS
cdef Flags UINT64FLAGS
cdef Flags SOFFSET
cdef Flags UOFFSET
cdef Flags VOFFSET


cdef void unpack(int flag_id, const unsigned char* buf, uint32_t head, void* value) noexcept nogil
cdef void pack(int flag_id, unsigned char* buf, uint32_t head, void* value) noexcept nogil
