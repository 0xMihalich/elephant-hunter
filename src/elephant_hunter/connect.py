from pathlib import Path
from types import TracebackType
from typing import Any, TYPE_CHECKING

from psycopg import Connection, Copy, Cursor

from .clickhouse import get_custom_columns, send_to_clickhouse_table
from .connector import Connector
from .column import CustomPGColumn, PGColumn
from .convertor import ElephantHunter
from .errors import ElephantHunterAttributeError, ElephantHunterClickhouseError
from .mode_selector import _mode_selector
from .multiquery import _execute_multiquery

if TYPE_CHECKING:
    from .enums import ElephantClickhouseMode


class ElephantConnect:
    """Postgres connection over psycopg with ElephantHunter streaming."""

    def __init__(
        self,
        connector: Connector,
        clickhouse: Connector | None = None,
    ) -> None:
        """Class initialization."""

        self._connector = connector
        self._clickhouse = clickhouse
        self._connection = Connection.connect(
            autocommit=True,
            **self._connector._asdict(),
        )
        self._cursor = self._connection.cursor()
        self._queries_path = Path(__file__).absolute().parent / "queries"
        self._clickhouse_mode: ElephantClickhouseMode | None = None

        if self._clickhouse:
            self.init_clickhouse(self._clickhouse)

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

        copy_query = self.__generate_query("copy", table_name)
        return self.cursor.copy(copy_query)

    @property
    def connection(self) -> Connection:
        return self._connection

    @property
    def cursor(self) -> Cursor:
        return self._cursor

    def init_clickhouse(self, connector: Connector) -> None:
        """Init Clickhouse connection."""

        self._clickhouse = connector
        self._clickhouse_mode = _mode_selector(self._clickhouse.host)

    def get_hunter(
        self,
        query: str | None = None,
        table_name: str | None = None,
        custom_columns: dict[int, CustomPGColumn] | None = None,
        rows_per_batch: int = 8192,
        zstd_level: int = 3,
        string_uuid: bool = True,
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
            return ElephantHunter(
                columns,
                pgcopy,
                rows_per_batch,
                zstd_level,
                string_uuid,
            )

    def to_clickhouse(
        self,
        clickhouse_table: str,
        query: str | None = None,
        table_name: str | None = None,
        rows_per_batch: int = 8192,
        zstd_level: int = 1,
        timeout: int = 1200,
        string_uuid: bool = True,
        custom_columns_from_ch: bool = False,
    ) -> ElephantHunter:
        """Send arrow stream from postgres to clickhouse.
        Return ElephantHunter object for get Arrow Stream data params."""

        if not self._clickhouse and not self._clickhouse_mode:
            raise ElephantHunterClickhouseError("Clickhouse not defined.")

        if custom_columns_from_ch:
            custom_columns = get_custom_columns(
                self._clickhouse,
                self._clickhouse_mode,
                table_name,
                timeout,
            )
        else:
            custom_columns = None

        hunter = self.get_hunter(
            query,
            table_name,
            custom_columns,
            rows_per_batch,
            zstd_level,
            string_uuid,
        )
        send_to_clickhouse_table(
            self._clickhouse,
            self._clickhouse_mode,
            hunter,
            clickhouse_table,
            timeout,
        )
        return hunter

    def close(self):
        self._cursor.close()
        self._connection.close()
