cdef class _MallocBuffer:
    cdef unsigned char* ptr
    cdef Py_ssize_t size


cdef _MallocBuffer new_malloc_buffer(unsigned char* ptr, size_t size)
