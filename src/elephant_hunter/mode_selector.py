from socket import create_connection

from .enums import ElephantClickhouseMode
from .errors import ElephantHunterClickhouseError


def __port_checker(
    host: str,
    mode: ElephantClickhouseMode,
    timeout: float,
) -> bool:
    """Is Clickhouse port available."""

    try:
        with create_connection((host, mode.value), timeout=timeout):
            return True
    except TimeoutError:
        return False


def _mode_selector(host: str, timeout: float = 0.01) -> ElephantClickhouseMode:
    """Select available Clickhouse mode."""

    for mode in ElephantClickhouseMode:
        if __port_checker(host, mode, timeout):
            return mode
    else:
        raise ElephantHunterClickhouseError("Server not available.")
