from .enums import ElephantClickhouseMode
from .column import CustomPGColumn
from .connector import Connector
from .convertor import ElephantHunter


def get_custom_columns(
    connector: Connector,
    mode: ElephantClickhouseMode,
    table: str,
    timeout: int = 1200,
) -> dict[int, CustomPGColumn]:
    """Get CustomPGColumn dictionary from clickhouse table."""


def send_to_clickhouse_table(
    connector: Connector,
    mode: ElephantClickhouseMode,
    hunter: ElephantHunter,
    table: str,
    timeout: int = 1200,
) -> None:
    """Send arrow stream into clickhouse table."""
