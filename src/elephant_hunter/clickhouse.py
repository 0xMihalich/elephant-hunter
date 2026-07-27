from typing import TYPE_CHECKING
from urllib3 import request

from .connector import Connector
from .convertor import ElephantHunter
from .errors import ElephantHunterClickhouseError

if TYPE_CHECKING:
    from urllib3.response import HTTPResponse


def _to_clickhouse_table(
    table: str,
    hunter: ElephantHunter,
    connector: Connector,
    timeout: int = 1200,
) -> None:
    """Send arrow stream into clickhouse table."""

    url = (
        f"http://{connector.host}:8123/?query="
        f"INSERT INTO {table} FORMAT ArrowStream"
    )
    headers = {
        "Accept": "*/*",
        "Connection": "keep-alive",
        "Accept-Encoding": "zstd",
        "Content-Encoding": "zstd",
        "Content-Type": "application/octet-stream",
        "Transfer-Encoding": "chunked",
        "X-ClickHouse-User": connector.user,
        "X-ClickHouse-Key": connector.password,
        "X-ClickHouse-Format": "ArrowStream",
        "X-Content-Type-Options": "nosniff",
    }
    try:
        response: HTTPResponse = request(
            method="POST",
            url=url,
            body=hunter.zstd_stream(),
            headers=headers,
            preload_content=False,
            timeout=timeout,
        )

        if response.status != 200:
            raise ElephantHunterClickhouseError(response.data.decode("utf-8"))
    finally:
        response.close()
