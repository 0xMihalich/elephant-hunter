from pathlib import Path
from types import TracebackType
from typing import Any

from psycopg import Connection, Copy, Cursor

from .clickhouse import _to_clickhouse_table
from .connector import Connector
from .column import CustomPGColumn, PGColumn
from .convertor import ElephantHunter
from .errors import ElephantHunterAttributeError
from .multiquery import _execute_multiquery


class ElephantConnect:
    """Postgres connection over psycopg with ElephantHunter streaming."""

    def __init__(self, connector: Connector) -> None:
        """Class initialization."""

        self._connector = connector
        self._connection = Connection.connect(
            autocommit=True,
            **self._connector._asdict(),
        )
        self._cursor = self._connection.cursor()
        self._queries_path = Path(__file__).absolute().parent / "queries"

    def __enter__(self) -> "ElephantConnect":
        return self

    def __exit__(
        self,
        exc_type: type[BaseException] | None,
        exc_val: BaseException | None,
        exc_tb: TracebackType | None,
    ) -> None:
        _ = exc_type, exc_val, exc_tb
        self.close()

    def __generate_query(self, query: str, *args: Any) -> str:
        path = self._queries_path / f"{query}.sql"
        return path.read_text(encoding="utf-8").format(*args)

    def __get_columns(
        self,
        query: str | None = None,
        table_name: str | None = None,
    ) -> list[PGColumn]:
        if query:
            self._cursor.execute(
                f"select * from ({query}\n) as _nodata limit 0",
            )
            return [
                PGColumn(
                    column.name,
                    column.type_code,
                    column.precision or 0,
                    column.scale or 0,
                    int("[]" in str(column)),
                )
                for column in self._cursor.description
            ]

        if table_name:
            query = self.__generate_query("pgcolumn", table_name)
            self._cursor.execute(query)
            return [
                PGColumn(*column)
                for column in self._cursor.fetchall()
            ]

        raise ElephantHunterAttributeError("No query or table_name")

    def __get_copy(
        self,
        query: str | None = None,
        table_name: str | None = None,
    ) -> Copy:
        if query:
            table_name = f"({query}\n)"

        if not table_name:
            raise ElephantHunterAttributeError("No query or table_name")

        copy_query = self.__generate_query("copy_to", table_name)
        return self.cursor.copy(copy_query)

    @property
    def connection(self) -> Connection:
        return self._connection

    @property
    def cursor(self) -> Cursor:
        return self._cursor

    def get_hunter(
        self,
        query: str | None = None,
        table_name: str | None = None,
        custom_columns: dict[int, CustomPGColumn] | None = None,
        rows_per_batch: int = 8192,
        zstd_level: int = 3,
    ) -> ElephantHunter:
        """Get ElephantHunter from database."""

        if query:
            query = next(_execute_multiquery(query, self.cursor))

        columns = self.__get_columns(query, table_name)

        if custom_columns:
            for num, custom in custom_columns.items():
                column = columns[num]

                if custom:
                    name = column.name
                    nested = column.nested
                    column.name = custom.name or name
                    column.nested = custom.nested or nested

                columns[num] = column

        with self.__get_copy(query, table_name) as pgcopy:
            return ElephantHunter(columns, pgcopy, rows_per_batch, zstd_level)

    def to_clickhouse(
        self,
        clickhouse_table: str,
        clickhouse_connector: Connector,
        query: str | None = None,
        table_name: str | None = None,
        custom_columns: dict[int, CustomPGColumn] | None = None,
        rows_per_batch: int = 8192,
        zstd_level: int = 1,
        timeout: int = 1200,
    ) -> ElephantHunter:
        """Send arrow stream from postgres to clickhouse.
        Return ElephantHunter object for get Arrow Stream data params."""

        hunter = self.get_hunter(
            query,
            table_name,
            custom_columns,
            rows_per_batch,
            zstd_level,
        )
        _to_clickhouse_table(
            clickhouse_table,
            hunter,
            clickhouse_connector,
            timeout,
        )
        return hunter

    def close(self):
        self._cursor.close()
        self._connection.close()
