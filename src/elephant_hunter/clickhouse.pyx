from pyarrow._flight import (
    FlightClient,
    FlightDescriptor,
    FlightCallOptions,
    FlightServerError,
)
from pyarrow.ipc import IpcWriteOptions, open_stream
from pyarrow.lib import Codec
from urllib3 import request

from elephant_hunter.enums import ElephantClickhouseMode
from elephant_hunter.errors import ElephantHunterClickhouseError
from elephant_hunter.column import CustomPGColumn
from elephant_hunter.connector import Connector
from elephant_hunter.convertor cimport ElephantHunter


def make_url(connector: Connector, mode: ElephantClickhouseMode) -> str:
    """Make Clickhouse url."""

    if mode is ElephantClickhouseMode.DUMBO:
        return f"grpc://{connector.host}:9090"

    if mode is ElephantClickhouseMode.JUMBO:
        return f"http://{connector.host}:8123"

    return f"https://{connector.host}:{mode.value}"


def _http_writer(
    url: str,
    user: str,
    password: str,
    table: str,
    hunter: ElephantHunter,
    timeout: int,
) -> None:
    """Send arrow into clickhouse table in http mode."""

    cdef object response
    cdef str error_msg
    cdef str codec = "zstd"
    cdef str command = f"INSERT INTO {table} FORMAT ArrowStream"
    cdef str http_url = f"{url}/?query={command}"
    cdef dict headers = {
        "Accept": "*/*",
        "Connection": "keep-alive",
        "Accept-Encoding": codec,
        "Content-Encoding": codec,
        "Content-Type": "application/octet-stream",
        "Transfer-Encoding": "chunked",
        "X-ClickHouse-User": user,
        "X-ClickHouse-Key": password,
        "X-ClickHouse-Format": "ArrowStream",
        "X-Content-Type-Options": "nosniff",
    }

    try:
        response = request(
            method="POST",
            url=http_url,
            body=hunter.zstd_stream(),
            headers=headers,
            preload_content=False,
            timeout=timeout,
        )

        if response.status != 200:
            error_msg = response.data.decode("utf-8")
            raise ElephantHunterClickhouseError(error_msg)
    finally:
        response.close()


cdef void _flight_writer(
    str url,
    str user,
    str password,
    str table,
    ElephantHunter hunter,
):
    """Send arrow into clickhouse table in flight mode."""

    cdef str command = f"INSERT INTO {table} FORMAT Arrow"
    cdef object descriptor = FlightDescriptor.for_command(command)
    cdef object write_options = IpcWriteOptions(compression=Codec("zstd"))
    cdef object client, options, reader, writer, batch
    cdef tuple headers
    cdef str error_msg

    try:
        client = FlightClient(url)
        headers = client.authenticate_basic_token(user, password)
        options = FlightCallOptions(
            headers=[headers],
            write_options=write_options,
        )
        with open_stream(hunter) as reader:
            writer, _ = client.do_put(descriptor, reader.schema, options)

            with writer:
                for batch in reader:
                    writer.write_batch(batch)
    except FlightServerError as error:
        error_msg = str(error)[22:]
        raise ElephantHunterClickhouseError(error_msg)
    finally:
        client.close()


def _http_columns(
    url: str,
    user: str,
    password: str,
    command: str,
    timeout: int,
) -> dict[int, CustomPGColumn]:
    """Get CustomPGColumn dictionary from clickhouse table in http mode."""

    cdef str http_url = f"{url}/?query={command}"
    cdef dict headers = {
        "X-ClickHouse-User": user,
        "X-ClickHouse-Key": password,
        "X-ClickHouse-Format": "JSONCompactColumns",
    }

    try:
        response = request(
            method="POST",
            url=http_url,
            headers=headers,
            timeout=timeout,
        )

        if response.status != 200:
            error_msg = response.data.decode("utf-8")
            raise ElephantHunterClickhouseError(error_msg)

        schema = response.json()
        return {
            num: CustomPGColumn(name, dtype.count("Array"))
            for num, (name, dtype) in enumerate(zip(*schema[:2]))
        }
    finally:
        response.close()


cdef dict _flight_columns(str url, str user, str password, str command):
    """Get CustomPGColumn dictionary from clickhouse table in flight mode."""

    cdef object client, headers, options, descriptor, reader, table
    cdef list flight_info, row
    cdef int num
    cdef str error_msg

    try:
        client = FlightClient(url)
        headers = client.authenticate_basic_token(user, password)
        options = FlightCallOptions(headers=[headers])
        descriptor = FlightDescriptor.for_command(command)
        flight_info = client.get_flight_info(descriptor, options)

        if not flight_info.endpoints:
            error_msg = "No endpoints returned from Flight server"
            raise ElephantHunterClickhouseError(error_msg)

        reader = client.do_get(flight_info.endpoints[0].ticket, options)
        table = reader.read_all()
        return {
            num: CustomPGColumn(row["name"], row["type"].count("Array"))
            for num, row in enumerate(table.to_pylist())
        }
    except FlightServerError as error:
        error_msg = str(error)[22:]
        raise ElephantHunterClickhouseError(error_msg)
    finally:
        client.close()


def get_custom_columns(
    connector: Connector,
    mode: ElephantClickhouseMode,
    table: str,
    timeout: int = 1200,
) -> dict[int, CustomPGColumn]:
    """Get CustomPGColumn dictionary from clickhouse table."""

    cdef str url = make_url(connector, mode)
    cdef str command = f"DESCRIBE TABLE {table}"
    cdef str user = connector.user
    cdef str password = connector.password

    if mode is ElephantClickhouseMode.DUMBO:
        return _flight_columns(url, user, password, command)

    return _http_columns(url, user, password, command, timeout)


def send_to_clickhouse_table(
    connector: Connector,
    mode: ElephantClickhouseMode,
    hunter: ElephantHunter,
    table: str,
    timeout: int = 1200,
) -> None:
    """Send arrow stream into clickhouse table."""

    cdef str url = make_url(connector, mode)
    cdef str user = connector.user
    cdef str password = connector.password

    if mode is ElephantClickhouseMode.DUMBO:
        return _flight_writer(url, user, password, table, hunter)

    _http_writer(url, user, password, table, hunter, timeout)
