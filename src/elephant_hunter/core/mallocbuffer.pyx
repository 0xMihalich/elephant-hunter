from cpython.buffer cimport Py_buffer, PyBUF_WRITABLE
from libc.stdlib cimport free


cdef class _MallocBuffer:
    """Owns a malloc/calloc block and frees it when garbage collected.

    Exposes the block through the buffer protocol so it can back a
    memoryview without copying. Unlike PyMemoryView_FromMemory, the
    underlying allocation is released once the last consumer is gone.
    """

    def __cinit__(self):
        self.ptr = NULL
        self.size = 0

    def __dealloc__(self):
        if self.ptr != NULL:
            free(self.ptr)
            self.ptr = NULL

    def __getbuffer__(self, Py_buffer* buffer, int flags):
        buffer.buf = <void*>self.ptr
        buffer.obj = self
        buffer.len = self.size
        buffer.itemsize = 1
        buffer.readonly = 0 if (flags & PyBUF_WRITABLE) else 1
        buffer.ndim = 1
        buffer.format = NULL
        buffer.shape = NULL
        buffer.strides = NULL
        buffer.suboffsets = NULL
        buffer.internal = NULL

    def __releasebuffer__(self, Py_buffer* buffer):
        pass


cdef _MallocBuffer new_malloc_buffer(unsigned char* ptr, size_t size):
    """Wrap an already-allocated block in an owner object.

    Takes ownership of ``ptr`` unconditionally: if creating the owner
    object itself fails (e.g. MemoryError while allocating the Python
    object), the raw block is freed here so it cannot leak.
    """

    cdef _MallocBuffer buf

    try:
        buf = _MallocBuffer.__new__(_MallocBuffer)
    except BaseException:
        free(ptr)
        raise

    buf.ptr = ptr
    buf.size = <Py_ssize_t>size
    return buf
