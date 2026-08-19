from collections.abc import Generator
from datetime import date
from uuid import UUID, uuid4
from secrets import choice, token_urlsafe
from random import randint, uniform

from pgpack import PGCopyWriter, PGOid  # pip install pgpack


columns = [
    PGOid.date,  # period
    PGOid.uuid,  # operation_guid
    PGOid.varchar,  # token
    PGOid.float8,  # score
    PGOid.int4,  # value
]

def gen_data(rows: int) -> Generator[tuple[date, UUID, str, float, int]]:
    for _ in range(rows):
        year = date.today().year
        month = choice(range(1, 12))
        day = choice(range(1, 28))
        yield date(year, month, day), uuid4(), token_urlsafe(16), uniform(0.1, 10.9), randint(1, 100)  # noqa: E501, S311


with open("examples/binary/dump.pgcopy", "wb") as file:
    writer = PGCopyWriter(columns, file)
    writer.write(gen_data(1_000_000))
