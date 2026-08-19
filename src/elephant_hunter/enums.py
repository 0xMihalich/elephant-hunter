from enum import IntEnum


class ElephantClickhouseMode(IntEnum):
    """Clickhouse connection mode."""

    DUMBO = 9090
    MUMBO = 8443
    JUMBO = 8123
    COCOJUMBO = 443
