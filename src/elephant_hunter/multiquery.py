from collections.abc import Generator

from pglast import split, parse_sql
from pglast.ast import SelectStmt
from pglast.error import Error
from psycopg import Cursor


def _execute_multiquery(
    multiquery: str,
    cursor: Cursor,
) -> Generator[str, None, None]:
    """Return first select from multiquery."""

    for query in split(multiquery, False):
        try:
            if parse_sql(query)[0].stmt.__class__ is SelectStmt:
                yield query
                continue
        except Error:
            """Greenplum syntax exception."""

        cursor.execute(query)
