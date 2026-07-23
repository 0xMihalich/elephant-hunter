# Version History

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
