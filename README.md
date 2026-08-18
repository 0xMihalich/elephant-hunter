# ElephantHunter PostgreSQL COPY TO BINARY -> Apache Arrow IPC

## Описание

`elephant-hunter` - это высокопроизводительный конвертер из бинарного формата PostgreSQL (`COPY TO BINARY`) в Apache Arrow IPC Stream.

Реализован на Cython с ручным управлением памятью и работой без GIL, что обеспечивает скорость, близкую к нативным C/C++ решениям.

## Установка

Из локальной директории

```bash
pip install .
```

Из репозитория

```bash
pip install git+https://adm-dwh-git.dns-shop.ru/de_dune/elephant_hunter.git
```

## Использование

```python
from elephant_hunter import ElephantHunter, PGColumn, Oid

columns = [
    PGColumn("id", Oid.INT4),
    PGColumn("name", Oid.TEXT),
    PGColumn("salary", Oid.NUMERIC, precision=10, scale=2),
    PGColumn("created_at", Oid.TIMESTAMP),
]

pgcopy = "dumps/data.pgcopy"

hunter = ElephantHunter(columns, pgcopy, rows_per_batch=8192)

# Генерация Apache Arrow Stream (байты)
for batch in hunter.stream():
    # batch - это memoryview
    # можно сразу писать в файл или отправлять по сети
    pass

# Запись в файл
hunter.write("data.arrow")

# Информация
print(hunter)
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
| `TIME`, `TIMETZ` | Time32[`us`] |
| `TIMESTAMP` | Timestamp[`us`] |
| `TIMESTAMPTZ` | Timestamp[`us`, tz=UTC] |
| `INTERVAL` | Interval[`month_day_nano`] |
| `UUID` | Utf8, FixedSizeBinary[`16`] |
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
| `precision` | `int \ None` | Для NUMERIC (по умолчанию 38) |
| `scale` | `int \ None` | Для NUMERIC (по умолчанию 0) |
| `nested` | `int \ None` | Количество уровней вложенности для массивов |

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

### `ElephantHunter`

Основной класс для конвертации.

```python
ElephantHunter(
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

- Python 3.10+
- Cython (для сборки)
- libc (стандартная C библиотека)
- pglast==8.4 (Парсинг SQL запросов)
- psycopg==3.3.4 (Клиент для соединения с Postgres)
- pyarrow==25.0.1 (Библиотека для работы Flight и Arrow форматом)
- urllib3==2.7.0 (Библиотека для работы с HTTP протоколом)
- zstandard==0.25.0 (ZSTD сжатие)
