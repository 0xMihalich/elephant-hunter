from cpython.memoryview cimport PyMemoryView_GET_BUFFER, PyMemoryView_FromMemory
from cpython.buffer cimport Py_buffer, PyBUF_WRITE
from libc.stdint cimport int32_t
from libc.stdlib cimport malloc
from libc.string cimport memcpy

from elephant_hunter.core.arrowlib.builder cimport Builder
from elephant_hunter.core.arrowlib.codecs cimport write_int32


cdef memoryview EOF_DATA = memoryview(b"")


cdef memoryview _send_message(memoryview data):
    cdef:
        Py_buffer* buf
        int32_t data_len = data.nbytes
        size_t total_len = (8 + data_len + 7) & ~7
        unsigned char* dst = <unsigned char*>malloc(total_len)
        unsigned char* src
        memoryview result

    if dst == NULL:
        raise MemoryError()

    write_int32(dst, 0, -1)
    write_int32(dst, 4, <int32_t>(total_len - 8))

    if data_len > 0:
        buf = PyMemoryView_GET_BUFFER(data)
        src = <unsigned char*>buf.buf
        memcpy(dst + 8, src, data_len)

    return PyMemoryView_FromMemory(<char*>dst, total_len, PyBUF_WRITE)


cdef memoryview create_message(
    Builder builder,
    size_t offset,
    size_t body_length,
    int message_type,
):
    builder.start_object(5)
    builder.prepend_int16_slot(0, 4, 0)
    builder.prepend_uint8_slot(1, message_type, 0)
    builder.prepend_uoffset_relative_slot(2, offset, 0)
    builder.prepend_int64_slot(3, body_length, 0)
    message_offset = builder.end_object()
    builder.finish(message_offset)
    return _send_message(builder.output())


cdef memoryview eof_message():
    return _send_message(EOF_DATA)
