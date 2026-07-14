from libc.stdio cimport fopen, fclose, fread
from libc.stdlib cimport malloc, free
from libc.string cimport memcpy
from cpython.bytes cimport PyBytes_AsString


cdef extern from "Python.h":
    int PyObject_AsFileDescriptor(object p)
    object PyObject_CallMethod(object obj, const char* name, const char* format, ...)


cdef class Reader:
    """Read data from local file or BytesIO into C-buffer."""

    def __cinit__(self, object source):
        """Cython initialization."""

        self._file = NULL
        self._py_source = None
        self._use_python_read = False
        self._closed = True
        self.read_count = 0

        if isinstance(source, bytes):
            self._file = fopen(<const char*>source, "rb")
            if self._file == NULL:
                raise FileNotFoundError()
        elif hasattr(source, "read"):
            self._py_source = source
            self._use_python_read = True
        else:
            raise BufferError("Not BufferedReader object.")

        self._closed = False

    def __dealloc__(self):
        """Deallocate."""

        self.close()

    cdef size_t _read_from_file(self, unsigned char** buffer, size_t size):
        """Read from C FILE*."""

        cdef size_t nread
        if self._file == NULL:
            return 0
        buffer[0] = <unsigned char*>malloc(size)
        nread = fread(buffer[0], 1, size, self._file)
        self.read_count += nread
        return nread

    cdef size_t _read_from_python(self, unsigned char** buffer, size_t size):
        """Read from BytesIO."""

        cdef size_t nread
        cdef const unsigned char* src
        cdef bytes data = self._py_source.read(size)
        nread = len(data)
        if nread == 0:
            return 0
        buffer[0] = <unsigned char*>malloc(nread)
        src = <const unsigned char*>PyBytes_AsString(data)
        memcpy(buffer[0], src, nread)
        self.read_count += nread
        return nread

    cdef size_t read_bytes(self, unsigned char** buffer, size_t size) except *:
        """Read size into buffer."""

        if self._closed:
            raise RuntimeError("File is closed.")

        if self._use_python_read:
            return self._read_from_python(buffer, size)
        return self._read_from_file(buffer, size)

    cpdef memoryview read(self, size_t size):
        """Read into memoryview."""

        cdef memoryview buffer
        cdef unsigned char* _buffer = NULL
        cdef size_t nread = self.read_bytes(&_buffer, size)
        buffer = memoryview(_buffer[:nread])
        free(_buffer)
        return buffer

    cpdef void close(self):
        """Close file."""

        if self._file != NULL:
            fclose(self._file)
            self._file = NULL

        self._closed = True
