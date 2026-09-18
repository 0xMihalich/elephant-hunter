# Version History

## 0.2.7

* Fix memory leak in Arrow IPC message/body buffers (memoryview now owns its allocation)
* Fix numeric_codec corrupting NUMERIC/DECIMAL values (digit expansion wrote to a single index)
* Fix numeric_codec advancing pgcopy cursor twice, corrupting NUMERIC elements inside arrays
* Fix array_codec tracking pgcopy length instead of Arrow data size, corrupting elements after a shorter one (e.g. NaN) in NUMERIC arrays
* Add bounds guard for ndigits in numeric_codec against stack buffer overflow
* Validate per-value length in PGExtractor and raise ElephantHunterError on corrupt input
* Reuse a single scratch buffer per value instead of malloc/free per cell in the hot loop
* Fix scratch buffer leak on realloc failure in PGExtractor
* Add core.mallocbuffer module (_MallocBuffer owner class)

## 0.2.6

* Add function get_custom_columns()
* Fix function create_schema()
* Fix working with arrays
* Refactor examples
* Refactor method ElephantConnect.to_clickhouse()
* Rename copy_to.sql -> copy.sql
* Delete copy_from.sql
* Delete attribute timeout from method ElephantConnect.init_clickhouse()
* Update README.md

## 0.2.5

* Add UUID to uuid string function
* Add optional parameter string_uuid: bool. Default is True
* Update README.md

## 0.2.4

* Add dependencies pyarrow==25.0.1
* Add Flight mode
* Add Enum ElephantClickhouseMode
* Add Cython code for send Arrow Stream into Clickhouse table
* Add auto select best available Clickhouse port (9090, 8443, 8123, 443)
* Add optional argument clickhouse into method ElephantConnect.`__init__`()
* Add more examples
* Change method ElephantConnect.to_clickhouse()
* Fix & Refactor method ElephantHunter.__string_size()
* Update README.md

## 0.2.3

* Add dependencies pglast==8.4
* Add dependencies urllib3==2.7.0
* Add multiquery support
* Add method ElephantConnect.to_clickhouse()
* Rename connector.py -> connect.py
* Rename PGConnector -> Connector
* Rename ElephantConnect._connect -> ElephantConnect._connection
* Fix timestamp schema unit
* Update README.md

## 0.2.2

* Refactor `__init__`.py
* Add error class ElephantHunterAttributeError
* Add dataclass CustomColumn
* Add dependencies psycopg==3.3.4
* Add dependencies zstandard==0.25.0
* Add requirements.txt
* Add class ElephantConnect
* Add class ZSTDCompressor
* Add method ElephantHunter.zstd_stream()
* Add bool parameter compressed into method ElephantHunter.write(). Default is False
* Add int parameter zstd_level into method ElephantHunter.`__init__`(). Default is 3
* Change method ElephantHunter.`__repr__`()

## 0.2.1

* Change PGColumn class NamedTuple -> dataclass
* Improve class Reader working with psycopg.Copy object
* Refactor method Reader.read()
* Refactor class ElephantHunter
* Add CHANGELOG.md

## 0.2.0

* Change project name pgarrow -> elephant_hunter
* Update README.md
* Rename class PGArrow -> ElephantHunter
* Rename error class PGArrowError -> ElephantHunterError
* Rename error class PGArrowValueError -> ElephantHunterValueError
* Add ElephantHunter.`__repr__`() method
* Refactor code

## 0.1.2

* Optimize compile options
* Refactor class Reader
* Refactor class PGExtractor 
* Optimize buffers sizes

## 0.1.1

* Change returning values to memoryview only
* Fix memset error
* Refactor code

## 0.1.0

First stable release
