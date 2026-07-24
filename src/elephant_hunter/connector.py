from pathlib import Path
from typing import Any, NamedTuple
from psycopg import Connection, Copy, Cursor

from .convertor import ElephantHunter
from .errors import ElephantHunterAttributeError
from .column import CustomPGColumn, PGColumn


class PGConnector(NamedTuple):
    """Postgres connector params."""

    host: str
    dbname: str
    user: str
    password: str
    port: int


class ElephantConnect:
    """Postgres connection over psycopg with ElephantHunter streaming."""

    def __init__(self, connector: PGConnector) -> None:
        """Class initialization."""

        self._connector = connector
        self._connect = Connection.connect(
            autocommit=True,
            **connector._asdict(),
        )
        self._cursor = self._connect.cursor()
        self._queries_path = Path(__file__).absolute().parent / "queries"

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
        return self._connect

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

    def close(self):
        self._cursor.close()
        self._connect.close()
