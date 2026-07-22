from libc.stdint cimport int32_t, uint32_t
from libc.stdio cimport sprintf
from libc.string cimport memcpy

from elephant_hunter.core.pgcodecs.io cimport read_double, read_uint32
from elephant_hunter.core.nested cimport NestedBufferCollector


cdef void point_codec(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Converts a Point to the string '(x, y)'."""

    cdef double x = read_double(pgcopy_buffer)
    cdef double y = read_double(pgcopy_buffer)
    cdef char[128] buf
    cdef int pos = sprintf(buf, "(%g, %g)", x, y)
    memcpy(arrow_buffer[0], buf, pos)
    arrow_buffer[0] += pos


cdef void line_codec(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Converts a Line (Ax + By + C = 0) to the string '(A, B, C)'."""

    cdef double a = read_double(pgcopy_buffer)
    cdef double b = read_double(pgcopy_buffer)
    cdef double c = read_double(pgcopy_buffer)
    cdef char[128] buf
    cdef int pos = sprintf(buf, "(%g, %g, %g)", a, b, c)
    memcpy(arrow_buffer[0], buf, pos)
    arrow_buffer[0] += pos


cdef void lseg_codec(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Converts a LineString (lseg) to the string '[(x1, y1), (x2, y2)]'."""

    cdef double x1 = read_double(pgcopy_buffer)
    cdef double y1 = read_double(pgcopy_buffer)
    cdef double x2 = read_double(pgcopy_buffer)
    cdef double y2 = read_double(pgcopy_buffer)
    cdef char[256] buf
    cdef int pos = sprintf(buf, "[(%g, %g), (%g, %g)]", x1, y1, x2, y2)
    memcpy(arrow_buffer[0], buf, pos)
    arrow_buffer[0] += pos


cdef void box_codec(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Converts a Box to the string '((x1, y1), (x2, y2))'."""

    cdef double x1 = read_double(pgcopy_buffer)
    cdef double y1 = read_double(pgcopy_buffer)
    cdef double x2 = read_double(pgcopy_buffer)
    cdef double y2 = read_double(pgcopy_buffer)
    cdef char[256] buf
    cdef int pos = sprintf(buf, "((%g, %g), (%g, %g))", x1, y1, x2, y2)
    memcpy(arrow_buffer[0], buf, pos)
    arrow_buffer[0] += pos


cdef void circle_codec(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Converts a Circle to the string '((x, y), r)'."""

    cdef double x = read_double(pgcopy_buffer)
    cdef double y = read_double(pgcopy_buffer)
    cdef double r = read_double(pgcopy_buffer)
    cdef char[128] buf
    cdef int pos = sprintf(buf, "((%g, %g), %g)", x, y, r)
    memcpy(arrow_buffer[0], buf, pos)
    arrow_buffer[0] += pos


cdef void path_codec(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Converts a Path to the string '[(x1, y1), (x2, y2), ...]'."""

    cdef uint32_t is_closed = read_uint32(pgcopy_buffer)
    cdef uint32_t num_points = read_uint32(pgcopy_buffer)
    cdef char[4096] buf
    cdef int i, pos = 0
    cdef double x, y
    pos += sprintf(buf + pos, "[")

    for i in range(num_points):
        x = read_double(pgcopy_buffer)
        y = read_double(pgcopy_buffer)
        pos += sprintf(buf + pos, "(%g, %g)", x, y)

        if i < num_points - 1:
            buf[pos] = 44
            pos += 1

    pos += sprintf(buf + pos, "]")
    memcpy(arrow_buffer[0], buf, pos)
    arrow_buffer[0] += pos


cdef void polygon_codec(
    const unsigned char** pgcopy_buffer,
    unsigned char** arrow_buffer,
    int32_t length,
    NestedBufferCollector collector,
    int col_idx,
) noexcept nogil:
    """Converts a Polygon to the string '[(x1, y1), (x2, y2), ...]'."""

    cdef uint32_t num_points = read_uint32(pgcopy_buffer)
    cdef char[4096] buf
    cdef int i, pos = 0
    cdef double x, y
    pos += sprintf(buf + pos, "[")

    for i in range(num_points):
        x = read_double(pgcopy_buffer)
        y = read_double(pgcopy_buffer)
        pos += sprintf(buf + pos, "(%g, %g)", x, y)

        if i < num_points - 1:
            buf[pos] = 44
            pos += 1

    pos += sprintf(buf + pos, "]")
    memcpy(arrow_buffer[0], buf, pos)
    arrow_buffer[0] += pos
