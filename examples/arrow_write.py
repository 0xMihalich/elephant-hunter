from elephant_hunter import ElephantHunter, PGColumn, Oid
from time import time


columns = [
    PGColumn("period", Oid.DATE),
    PGColumn("operation_guid", Oid.UUID),
    PGColumn("token", Oid.VARCHAR),
    PGColumn("score", Oid.FLOAT8),
    PGColumn("value", Oid.INT4),
]
pgcopy = "examples/dump.pgcopy"
hunter = ElephantHunter(
    columns,
    pgcopy,
    rows_per_batch=8192,
    string_uuid=False,
)
start = time()
hunter.write("examples/binary/dump.arrow")
print(hunter)
print("Total seconds:", time() - start)
