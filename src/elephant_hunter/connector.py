from typing import NamedTuple


class Connector(NamedTuple):
    """Database connector params."""

    host: str
    dbname: str
    user: str
    password: str
    port: int
