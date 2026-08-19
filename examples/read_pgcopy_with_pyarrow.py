from elephant_hunter import ElephantHunter, PGColumn, Oid
from pyarrow import ipc


columns = [
    PGColumn("period", Oid.DATE),
    PGColumn("operation_guid", Oid.UUID),
    PGColumn("token", Oid.VARCHAR),
    PGColumn("score", Oid.FLOAT8),
    PGColumn("value", Oid.INT4),
]
pgcopy = "examples/binary/dump.pgcopy"
hunter = ElephantHunter(columns, pgcopy, rows_per_batch=8192)

with ipc.open_stream(hunter) as reader:
    print("Schema:", reader.schema)
    print("-" * 4)
    for batch in reader:
        print("Batch:", batch)
