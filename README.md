# ElephantHunter

**Высокопроизводительный конвертер PostgreSQL `COPY TO BINARY` -> Apache Arrow IPC Stream**

Написан на Cython с ручным управлением памятью и работой без GIL.

---

## Установка

```bash
pip install .
```

Или из репозитория:

```bash
pip install git+https://github.com/your-repo/elephant-hunter.git
```

---

## Быстрый старт

```python
from elephant_hunter import ElephantHunter, PGColumn, Oid

columns = [
    PGColumn("id", Oid.INT4),
    PGColumn("name", Oid.TEXT),
    PGColumn("salary", Oid.NUMERIC, precision=10, scale=2),
    PGColumn("created_at", Oid.TIMESTAMP),
]

hunter = ElephantHunter(columns, "dump.pgcopy", rows_per_batch=8192)

# Запись в файл
hunter.write("data.arrow")

# Или потоковая обработка
for batch in hunter.stream():
    # batch - memoryview с Arrow IPC данными
    pass
```

---

## Поддерживаемые типы

| PostgreSQL | Arrow |
|------------|-------|
| `BOOL` | Bool |
| `INT2`, `INT4`, `INT8` | Int16, Int32, Int64 |
| `FLOAT4`, `FLOAT8` | Float32, Float64 |
| `NUMERIC` | Decimal128(precision, scale) |
| `MONEY` | Decimal64(18, 2) |
| `TEXT`, `VARCHAR`, `BPCHAR`, `CHAR` | Utf8 |
| `BYTEA` | Binary |
| `DATE` | Date32[day] |
| `TIME`, `TIMETZ` | Time32[us] |
| `TIMESTAMP` | Timestamp[us] |
| `TIMESTAMPTZ` | Timestamp[us, tz=UTC] |
| `INTERVAL` | Interval[month_day_nano] |
| `UUID` | Utf8 или FixedSizeBinary[16] |
| `JSON`, `JSONB` | Utf8 |
| `XML` | Utf8 |
| `INET`, `CIDR` | Utf8 |
| `MACADDR`, `MACADDR8` | Utf8 |
| `OID` | UInt32 |
| `BIT` | UInt8 |
| `VARBIT` | Utf8 |
| `TSVECTOR`, `TSQUERY` | Utf8 |
| `POINT`, `LINE`, `LSEG`, `BOX`, `PATH`, `POLYGON`, `CIRCLE` | Utf8 |

---

## Массивы

```python
# Одномерный массив
PGColumn("tags", Oid._TEXT, nested=1)

# Двумерный массив
PGColumn("matrix", Oid._INT4, nested=2)
```

---

## Параметры PGColumn

| Параметр | Тип | Описание |
|----------|-----|----------|
| `name` | `str` | Имя колонки |
| `oid` | `int` | OID типа из PostgreSQL |
| `precision` | `int` | Для NUMERIC (по умолчанию 0) |
| `scale` | `int` | Для NUMERIC (по умолчанию 0) |
| `nested` | `int` | Уровни вложенности для массивов (по умолчанию 0) |

---

## API

### ElephantHunter

```python
ElephantHunter(
    columns: list[PGColumn],
    pgcopy: str | Path | BufferedReader,
    rows_per_batch: int = 8192,
    zstd_level: int = 1,
    string_uuid: bool = True,
)
```

**Методы:**

| Метод | Описание |
|-------|----------|
| `stream()` | Генератор memoryview с Arrow IPC данными |
| `zstd_stream()` | Генератор сжатых zstd данных |
| `write(path, compressed=False)` | Запись в файл |
| `read(size)` | Чтение указанного количества байт |
| `close()` | Закрытие ресурсов |

**Свойства:**

| Свойство | Описание |
|----------|----------|
| `num_columns` | Количество колонок |
| `total_rows` | Общее количество строк |
| `total_batches` | Количество батчей |
| `rows_per_batch` | Строк в батче (можно изменить) |
| `is_finished` | Флаг завершения чтения |
| `total_size` | Размер Arrow потока |
| `compressed_size` | Размер сжатого потока |

---

## Интеграция с ClickHouse

### HTTP

```python
from elephant_hunter import ElephantHunter, PGColumn, Oid
from elephant_hunter.clickhouse import send_to_clickhouse_table
from elephant_hunter.connector import Connector
from elephant_hunter.enums import ElephantClickhouseMode

clickhouse = Connector(
    host="clickhouse.example.com",
    dbname="",
    user="default",
    password="",
    port=8123,
)

hunter = ElephantHunter(columns, "dump.pgcopy")

send_to_clickhouse_table(
    connector=clickhouse,
    mode=ElephantClickhouseMode.JUMBO,  # HTTP
    hunter=hunter,
    table="default.table_name",
)
```

### Flight (gRPC)

```python
send_to_clickhouse_table(
    connector=clickhouse,
    mode=ElephantClickhouseMode.DUMBO,  # Flight
    hunter=hunter,
    table="default.table_name",
)
```

### Получение структуры таблицы

```python
from elephant_hunter.clickhouse import get_custom_columns

columns = get_custom_columns(
    connector=clickhouse,
    mode=ElephantClickhouseMode.JUMBO,
    table="default.table_name",
)
# Возвращает dict[int, CustomPGColumn]
```

---

## ElephantConnect

Интеграция с PostgreSQL через `psycopg`.

```python
from elephant_hunter import ElephantConnect, Connector

pg = Connector(
    host="localhost",
    dbname="test",
    user="postgres",
    password="",
    port=5432,
)

ch = Connector(
    host="clickhouse.example.com",
    dbname="",
    user="default",
    password="",
    port=8123,
)

with ElephantConnect(pg, ch) as econn:
    hunter = econn.to_clickhouse(
        clickhouse_table="default.target",
        query="SELECT * FROM source_table",
    )
    print(hunter.total_rows)
```

### Параметры to_clickhouse

| Параметр | Описание |
|----------|----------|
| `clickhouse_table` | Полное имя таблицы в ClickHouse |
| `query` | SQL запрос к PostgreSQL |
| `table_name` | Имя таблицы/вью в PostgreSQL |
| `rows_per_batch` | Строк в батче |
| `zstd_level` | Уровень сжатия (1-22) |
| `timeout` | Таймаут в секундах |
| `string_uuid` | UUID как строка |
| `custom_columns_from_ch` | Получить имена колонок из ClickHouse |

---

## Зависимости

- Python 3.10+
- Cython
- pyarrow == 25.0.1
- psycopg == 3.3.4
- pglast == 8.4
- urllib3 == 2.7.0
- zstandard == 0.25.0
