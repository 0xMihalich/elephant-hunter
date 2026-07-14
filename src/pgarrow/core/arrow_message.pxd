from pgarrow.core.arrowlib.builder cimport Builder


cdef bytearray _send_message(memoryview data)
cdef bytearray create_message(
    Builder builder,
    size_t offset,
    size_t body_length,
    int message_type,
)
cpdef bytearray eof_message()
