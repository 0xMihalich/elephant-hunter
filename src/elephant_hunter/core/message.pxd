from elephant_hunter.core.arrowlib.builder cimport Builder


cdef memoryview _send_message(memoryview data)
cdef memoryview create_message(
    Builder builder,
    size_t offset,
    size_t body_length,
    int message_type,
)
cdef memoryview eof_message()
