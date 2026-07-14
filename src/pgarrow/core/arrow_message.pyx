from cpython.memoryview cimport PyMemoryView_GET_BUFFER
from cpython.buffer cimport Py_buffer
from libc.stdint cimport int32_t
from libc.string cimport memcpy

from pgarrow.core.arrowlib cimport message
from pgarrow.core.arrowlib.builder cimport Builder
from pgarrow.core.arrowlib.codecs cimport write_int32


cdef memoryview EOF_DATA = memoryview(b"")


cdef bytearray _send_message(memoryview data):
    cdef:
        Py_buffer* buf
        int32_t data_len = data.nbytes
        size_t total_len = (8 + data_len + 7) & ~7
        bytearray message = bytearray(total_len)
        unsigned char* dst = <unsigned char*>message
        unsigned char* src

    write_int32(dst, 0, -1)
    write_int32(dst, 4, total_len - 8)

    if data_len > 0:
        buf = PyMemoryView_GET_BUFFER(data)
        src = <unsigned char*>buf.buf
        memcpy(dst + 8, src, data_len)

    return message


cdef bytearray create_message(
    Builder builder,
    size_t offset,
    size_t body_length,
    int message_type,
):
    message.start(builder)
    message.add_version(builder, message.MetadataVersion.V5)
    message.add_header_type(builder, message_type)
    message.add_header(builder, offset)
    message.add_body_length(builder, body_length)
    message_offset = message.end(builder)
    builder.finish(message_offset)
    return _send_message(builder.output())


cpdef bytearray eof_message():
    return _send_message(EOF_DATA)
