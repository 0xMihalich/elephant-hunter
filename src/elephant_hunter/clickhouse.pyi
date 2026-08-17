from .enums import ElephantClickhouseMode
from .connector import Connector
from .convertor import ElephantHunter


def send_to_clickhouse_table(
    connector: Connector,
    mode: ElephantClickhouseMode,
    hunter: ElephantHunter,
    table: str,
    timeout: int = 1200,
) -> None:
    """Send arrow stream into clickhouse table."""
