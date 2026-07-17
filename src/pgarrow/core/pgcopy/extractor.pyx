from cpython.memoryview cimport PyMemoryView_FromMemory
from cpython.buffer cimport PyBUF_READ
from libc.stdint cimport int16_t, int32_t
from libc.stdlib cimport malloc, free
from libc.string cimport memset, memcpy
from pathlib import Path

from pgarrow.core.arrow_map cimport item_size
from pgarrow.core.pgcopy.io_numbers cimport read_int16, read_int32, write_int32
from pgarrow.core.pgcopy.nested cimport NestedLevel, NestedColumn
from pgarrow.core.pgcopy.oid_map cimport _cleanup_io_functions, _init_io_functions, convert_by_oid
from pgarrow.core.pgcopy.reader cimport Reader
from pgarrow.core.pgcopy.utils cimport VARIABLE_STEP_SIZE, ensure_buffer_capacity, set_validity_bit


cdef bytes HEADER = b"PGCOPY\n\xff\r\n\x00"


cdef class PGExtractor:
    """Extract values as unsigned char** from pgcopy format."""

    def __init__(self, path: object, oids: list[int], nesting: list[int], rows_per_batch: int = 8192) -> None:
        """Class initialization."""

        cdef object _path
        cdef bytes header
        cdef int idx
        cdef NestedColumn* nested_columns = <NestedColumn*>malloc(self.columns * sizeof(NestedColumn))

        if isinstance(path, Path):
            _path = str(path).encode("utf-8")
        elif isinstance(path, str):
            _path = path.encode("utf-8")
        else:
            _path = path

        self._reader = Reader(_path)
        self.finished = False
        header = bytes(self._reader.read(11))

        if header != HEADER:
            self._reader.close()
            raise AssertionError("PGCopy signature not match!")

        self._reader.read(8)
        self.columns = self._extract_int16()

        if self.columns != len(oids):
            self._reader.close()
            raise AssertionError("Columns not match!")

        self.rows_per_batch = rows_per_batch
        self.batch_body_length = 0
        self.rows = 0
        self.batch_rows = 0
        self.oids = oids
        self.nesting = nesting
        self.type_sizes = []
        self.sizes = []
        self.offsets = []

        for idx in range(self.columns):
            self.type_sizes.append(item_size(self.oids[idx]))
            nested_columns[idx].idx = idx
            nested_columns[idx].nested = <int>self.nesting[idx]

        self.validity_buffers = <unsigned char**>malloc(self.columns * sizeof(unsigned char*))
        self.data_buffers = <unsigned char**>malloc(self.columns * sizeof(unsigned char*))
        self.offset_buffers = <unsigned char**>malloc(self.columns * sizeof(unsigned char*))
        self.data_sizes = <size_t*>malloc(self.columns * sizeof(size_t))
        self.data_capacities = <size_t*>malloc(self.columns * sizeof(size_t))
        self.validity_sizes = <size_t*>malloc(self.columns * sizeof(size_t))
        self.offset_sizes = <size_t*>malloc(self.columns * sizeof(size_t))
        self.null_counts = <size_t*>malloc(self.columns * sizeof(size_t))
        memset(self.null_counts, 0, self.columns * sizeof(size_t))
        self._nested_collector = NestedBufferCollector()
        self._nested_collector.cinit(nested_columns, self.columns)
        self._init_buffers()
        _init_io_functions()

    def __dealloc__(self) -> None:
        self._clear_buffers()
        free(self.null_counts)
        free(self.validity_buffers)
        free(self.data_buffers)
        free(self.offset_buffers)
        free(self.data_sizes)
        free(self.data_capacities)
        free(self.validity_sizes)
        free(self.offset_sizes)

    cdef int16_t _extract_int16(self):
        cdef unsigned char[2] _buffer
        cdef unsigned char* ptr = _buffer
        cdef int16_t length
        self._reader.read_bytes(&ptr, 2)

        with nogil:
            length = read_int16(<const unsigned char**>&ptr)

        if length == -1:
            self.close()

        return length

    cdef int32_t _extract_int32(self):
        cdef unsigned char[4] _buffer
        cdef unsigned char* ptr = _buffer
        self._reader.read_bytes(&ptr, 4)

        with nogil:
            return read_int32(<const unsigned char**>&ptr)

    cdef void _clear_buffers(self):
        """Initialize C-buffers for all columns."""

        for col_idx in range(self.columns):
            if self.validity_buffers[col_idx] != NULL:
                free(self.validity_buffers[col_idx])
            if self.data_buffers[col_idx] != NULL:
                free(self.data_buffers[col_idx])
            if self.offset_buffers[col_idx] != NULL:
                free(self.offset_buffers[col_idx])

    cdef void _init_buffers(self):
        """Initialize C-buffers for all columns."""

        cdef:
            int col_idx
            size_t validity_size = (self.rows_per_batch + 7) // 8
            size_t offset_buffer_size = ((self.rows_per_batch + 1) * 4 + 7) & ~7
            size_t fixed_size
            size_t data_size
            unsigned char* ptr

        for col_idx in range(self.columns):
            self.validity_buffers[col_idx] = <unsigned char*>malloc(validity_size)
            memset(self.validity_buffers[col_idx], 0, validity_size)
            self.validity_sizes[col_idx] = validity_size
            fixed_size = item_size(self.oids[col_idx])

            if fixed_size == 0:
                self.data_buffers[col_idx] = <unsigned char*>malloc(VARIABLE_STEP_SIZE * 100)
                self.data_sizes[col_idx] = 0
                self.data_capacities[col_idx] = VARIABLE_STEP_SIZE * 100
                self.offset_buffers[col_idx] = <unsigned char*>malloc(offset_buffer_size)
                self.offset_sizes[col_idx] = offset_buffer_size
                ptr = self.offset_buffers[col_idx]
                write_int32(&ptr, 0)
            else:
                data_size = self.rows_per_batch * fixed_size
                self.data_buffers[col_idx] = <unsigned char*>malloc(data_size)
                self.data_sizes[col_idx] = data_size
                self.data_capacities[col_idx] = data_size
                self.offset_buffers[col_idx] = NULL
                self.offset_sizes[col_idx] = 0

    cdef int32_t read_length(self, int col_idx, int row_idx):
        """Read length and configure nulls bitmap."""

        cdef int32_t length = self._extract_int32()
        return set_validity_bit(
            self.validity_buffers[col_idx],
            &self.null_counts[col_idx],
            length,
            row_idx,
        )

    cdef void reset_buffers(self):
        """Reset buffers for next batch without reallocation."""

        cdef:
            int col_idx
            size_t fixed_size

        self.batch_rows = 0
        self._nested_collector.clear_levels()
        memset(self.null_counts, 0, self.columns * sizeof(size_t))

        for col_idx in range(self.columns):
            memset(self.validity_buffers[col_idx], 0, self.validity_sizes[col_idx])
            self.null_counts[col_idx] = 0
            fixed_size = <size_t>self.type_sizes[col_idx]

            if fixed_size == 0:
                self.data_sizes[col_idx] = 0
                self.offset_sizes[col_idx] = ((self.rows_per_batch + 1) * 4 + 7) & ~7

    cpdef void compile_batch_buffers(self):
        """Read data into buffers until rows_per_batch or EOF."""

        cdef:
            int col_idx
            int row_idx = 0
            int32_t length
            unsigned char* pgcopy_buffer
            unsigned char* pgcopy_start
            unsigned char* arrow_ptr
            unsigned char* offset_ptr
            size_t fixed_size
            size_t start_pos

        self.reset_buffers()

        while not self.finished and row_idx < self.rows_per_batch:
            for col_idx in range(self.columns):
                length = self.read_length(col_idx, row_idx)
                fixed_size = <size_t>self.type_sizes[col_idx]

                if fixed_size != 0:
                    arrow_ptr = self.data_buffers[col_idx] + (row_idx * fixed_size)
                    offset_ptr = NULL
                else:
                    offset_ptr = self.offset_buffers[col_idx] + ((row_idx + 1) * 4)
                    arrow_ptr = self.data_buffers[col_idx] + self.data_sizes[col_idx]

                if length == 0:
                    if fixed_size != 0:
                        memset(arrow_ptr, 0, fixed_size)
                    else:
                        write_int32(&offset_ptr, <int32_t>self.data_sizes[col_idx])
                    continue

                pgcopy_buffer = <unsigned char*>malloc(length)
                self._reader.read_bytes(&pgcopy_buffer, <size_t>length)
                pgcopy_start = pgcopy_buffer

                if fixed_size == 0:
                    start_pos = self.data_sizes[col_idx]
                    ensure_buffer_capacity(
                        &self.data_buffers[col_idx],
                        &self.data_sizes[col_idx],
                        &self.data_capacities[col_idx],
                        <size_t>length
                    )
                    arrow_ptr = self.data_buffers[col_idx] + start_pos

                convert_by_oid(
                    self.oids[col_idx],
                    &pgcopy_buffer,
                    &arrow_ptr,
                    length,
                    self._nested_collector,
                    col_idx,
                )

                if fixed_size == 0:
                    self.data_sizes[col_idx] = arrow_ptr - self.data_buffers[col_idx]
                    write_int32(&offset_ptr, <int32_t>self.data_sizes[col_idx])

                free(pgcopy_start)

            row_idx += 1
            self.rows += 1
            self.batch_rows += 1
            self._extract_int16()

        self._calc_metadata()

    cpdef void set_batch_rows(self, size_t rows_per_batch):
        """Change batch size and reinitialize buffers."""

        if rows_per_batch <= 0:
            raise ValueError("rows_per_batch must be > 0")
        
        self.rows_per_batch = rows_per_batch
        self._clear_buffers()
        self._init_buffers()
        memset(self.null_counts, 0, self.columns * sizeof(size_t))

    cpdef void close(self):
        _cleanup_io_functions()
        self.finished = True
        self._reader.close()

    cdef size_t _align_to_8(self, size_t offset):
        """Align offset to 8 bytes."""

        return (offset + 7) & ~7

    cdef void _calc_metadata(self):
        cdef:
            int col_idx, num_levels, level_idx
            size_t validity_size
            size_t offset_size
            size_t data_size
            NestedLevel* lvl

        self.batch_body_length = 0
        self.sizes.clear()
        self.offsets.clear()

        for col_idx in range(self.columns):
            # 1. Validity внешнего уровня
            if self.null_counts[col_idx] > 0:
                validity_size = (self.batch_rows + 7) // 8
                self.offsets.append(self.batch_body_length)
                self.sizes.append(validity_size)
                self.batch_body_length += self._align_to_8(validity_size)
            else:
                self.offsets.append(0)
                self.sizes.append(0)

            # 2. Вложенные уровни (от верхнего к нижнему)
            if self._nested_collector.has_levels(col_idx):
                num_levels = self._nested_collector.col_level_count[col_idx]
                for level_idx in range(num_levels - 1, -1, -1):
                    lvl = self._nested_collector.get_level(col_idx, level_idx)
                    
                    # Validity только для уровня 0
                    if level_idx == 0:
                        validity_size = self._nested_collector.validity_sizes[col_idx]
                        if validity_size > 0:
                            self.offsets.append(self.batch_body_length)
                            self.sizes.append(validity_size)
                            self.batch_body_length += self._align_to_8(validity_size)
                        else:
                            self.offsets.append(0)
                            self.sizes.append(0)
                    elif level_idx != self._nested_collector.get_nesting(col_idx):
                        self.offsets.append(0)
                        self.sizes.append(0)
                    
                    # Offsets для этого уровня (всегда > 0)
                    self.offsets.append(self.batch_body_length)
                    self.sizes.append(lvl.offsets_size)
                    self.batch_body_length += self._align_to_8(lvl.offsets_size)
            else:
                # Нет вложенности — только offsets для переменных типов
                if self.type_sizes[col_idx] == 0:
                    offset_size = (self.batch_rows + 1) * 4
                    self.offsets.append(self.batch_body_length)
                    self.sizes.append(offset_size)
                    self.batch_body_length += self._align_to_8(offset_size)

            # 3. Data
            if self.type_sizes[col_idx] == 0:
                if self._nested_collector.has_levels(col_idx):
                    data_size = self._nested_collector.data_size[col_idx]
                else:
                    data_size = self.data_sizes[col_idx]
            else:
                data_size = self.batch_rows * <size_t>self.type_sizes[col_idx]

            self.offsets.append(self.batch_body_length)
            self.sizes.append(data_size)
            self.batch_body_length += self._align_to_8(data_size)

    cdef unsigned char* _build_body(self, size_t* body_size) except NULL:
        cdef:
            int col_idx, num_levels, level_idx
            size_t current_offset = 0
            size_t validity_size
            size_t offset_size
            size_t data_size
            unsigned char* body
            NestedLevel* lvl

        body = <unsigned char*>malloc(self.batch_body_length)
        if body == NULL:
            body_size[0] = 0
            return NULL
        memset(body, 0, self.batch_body_length)

        for col_idx in range(self.columns):
            # 1. Validity внешнего уровня
            if self.null_counts[col_idx] > 0:
                validity_size = (self.batch_rows + 7) // 8
                memcpy(body + current_offset, self.validity_buffers[col_idx], validity_size)
                current_offset += self._align_to_8(validity_size)

            # 2. Вложенные уровни
            if self._nested_collector.has_levels(col_idx):
                num_levels = self._nested_collector.col_level_count[col_idx]
                for level_idx in range(num_levels - 1, -1, -1):
                    lvl = self._nested_collector.get_level(col_idx, level_idx)
                    
                    # Validity только для уровня 0
                    if level_idx == 0:
                        validity_size = self._nested_collector.validity_sizes[col_idx]
                        if validity_size > 0:
                            memcpy(body + current_offset, self._nested_collector.validity_buffers[col_idx], validity_size)
                            current_offset += self._align_to_8(validity_size)
                    
                    # Offsets
                    memcpy(body + current_offset, lvl.offsets, lvl.offsets_size)
                    current_offset += self._align_to_8(lvl.offsets_size)
            else:
                # Нет вложенности
                if self.type_sizes[col_idx] == 0:
                    offset_size = (self.batch_rows + 1) * 4
                    memcpy(body + current_offset, self.offset_buffers[col_idx], offset_size)
                    current_offset += self._align_to_8(offset_size)

            # 3. Data
            if self.type_sizes[col_idx] == 0:
                if self._nested_collector.has_levels(col_idx):
                    data_size = self._nested_collector.data_size[col_idx]
                else:
                    data_size = self.data_sizes[col_idx]
            else:
                data_size = self.batch_rows * <size_t>self.type_sizes[col_idx]

            memcpy(body + current_offset, self.data_buffers[col_idx], data_size)
            current_offset += self._align_to_8(data_size)

        body_size[0] = self.batch_body_length
        return body

    cpdef memoryview build_body(self):
        """Build complete body and return as memoryview."""

        cdef:
            size_t total_size
            unsigned char* body = self._build_body(&total_size)

        if body == NULL:
            return memoryview(b"")

        return PyMemoryView_FromMemory(<char*>body, total_size, PyBUF_READ)
