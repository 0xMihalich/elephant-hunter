# pgarrow - PostgreSQL COPY TO BINARY to Apache Arrow IPC

## Описание

`pgarrow` - это высокопроизводительный конвертер из бинарного формата PostgreSQL (`COPY TO BINARY`) в Apache Arrow IPC Stream.

Реализован на Cython с ручным управлением памятью и работой без GIL, что обеспечивает скорость, близкую к нативным C/C++ решениям.

## Установка

Из локальной директории

```bash
pip install .
```

Из репозитория

```bash
pip install git+https://adm-dwh-git.dns-shop.ru/de_dune/pgarrow.git
```

## Использование

```python
from pgarrow import PGArrow, PGColumn, Oid

columns = [
    PGColumn("id", Oid.INT4),
    PGColumn("name", Oid.TEXT),
    PGColumn("salary", Oid.NUMERIC, precision=10, scale=2),
    PGColumn("created_at", Oid.TIMESTAMP),
]

pgcopy = "dumps/data.pgcopy"

pgarrow = PGArrow(columns, pgcopy, rows_per_batch=8192)

# Генерация Apache Arrow Stream (байты)
for batch in pgarrow.stream():
    # batch - это bytearray или memoryview
    # можно сразу писать в файл или отправлять по сети
    pass

# Запись в файл
pgarrow.write("data.arrow")

# Информация
print("Columns:", pgarrow.num_columns)
print("Total rows:", pgarrow.total_rows)
print("Finished:", pgarrow.is_finished)
```

## Поддерживаемые типы

| PostgreSQL OID | Arrow Type |
|----------------|------------|
| `BOOL` | Bool |
| `INT2`, `INT4`, `INT8` | Int16, Int32, Int64 |
| `FLOAT4`, `FLOAT8` | Float32, Float64 |
| `NUMERIC` | Decimal128(precision, scale) |
| `MONEY` | Decimal64(18, 2) |
| `TEXT`, `VARCHAR`, `BPCHAR`, `CHAR` | Utf8 |
| `BYTEA` | Binary |
| `DATE` | Date32[`day`] |
| `TIME`, `TIMETZ` | Time32[`ms`] |
| `TIMESTAMP` | Timestamp[`ms`] |
| `TIMESTAMPTZ` | Timestamp[`ms`, tz=UTC] |
| `INTERVAL` | Interval[`month_day_nano`] |
| `UUID` | FixedSizeBinary[`16`] |
| `JSON`, `JSONB` | Utf8 |
| `XML` | Utf8 |
| `INET`, `CIDR` | Utf8 |
| `MACADDR`, `MACADDR8` | Utf8 |
| `OID` | UInt32 |
| `BIT` | UInt8 |
| `VARBIT` | Utf8 |
| `TSVECTOR`, `TSQUERY` | Utf8 |
| `POINT`, `LINE`, `LSEG`, `BOX`, `PATH`, `POLYGON`, `CIRCLE` | Utf8 |

## Массивы

! На данный момент поддерживается корректное создание Schema, создание RecordBatch в разработке. !

```python
# Пример массива
columns = [
    PGColumn("tags", Oid._TEXT),          # массив строк
    PGColumn("matrix", Oid._INT4, nested=2),  # двумерный массив int
]
```

`PGColumn` параметры:

| Параметр | Тип | Описание |
|----------|-----|----------|
| `name` | `str` | Имя колонки |
| `oid` | `int` | OID типа из PostgreSQL |
| `precision` | `int | None` | Для NUMERIC (по умолчанию 38) |
| `scale` | `int | None` | Для NUMERIC (по умолчанию 0) |
| `nested` | `int | None` | Количество уровней вложенности для массивов |

## Классы

### `PGColumn`

Описывает колонку в pgcopy дампе.

```python
PGColumn(
    name: str,           # имя колонки
    oid: int,            # OID типа из PostgreSQL
    precision: int = 0,  # для NUMERIC
    scale: int = 0,      # для NUMERIC
    nested: int = 0,     # количество уровней вложенности (для массивов)
)
```

### `PGArrow`

Основной класс для конвертации.

```python
PGArrow(
    columns: list[PGColumn],
    pgcopy: str | Path | BufferedReader,
    rows_per_batch: int = 8192,  # количество строк в батче
)
```

#### Методы и свойства

| Метод/Свойство | Описание |
|----------------|----------|
| `stream()` | Генератор байтов Arrow Stream |
| `write(path)` | Запись в файл или файловый объект |
| `close()` | Закрывает pgcopy файл |
| `num_columns` | Количество колонок |
| `total_rows` | Общее количество строк |
| `is_finished` | Флаг завершения чтения |
| `rows_per_batch` | Количество строк в батче (можно изменить) |

## Особенности

- **Высокая производительность**: Cython + ручное управление памятью
- **Работа без GIL**: на критических участках
- **Потоковая обработка**: данные читаются батчами
- **Поддержка NULL**: корректная обработка через validity bitmap
- **Поддержка массивов**: вложенные списки любой глубины
- **Совместимость**: полное соответствие Arrow IPC формату

## Зависимости

- Python 3.8+
- Cython (для сборки)
- libc (стандартная C библиотека)
