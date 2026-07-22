from elephant_hunter import ElephantHunter, PGColumn, Oid


columns = [
    PGColumn("period", Oid.DATE),
    PGColumn("operation_guid", Oid.UUID),
    PGColumn("token", Oid.VARCHAR),
    PGColumn("score", Oid.FLOAT8),
    PGColumn("value", Oid.INT4),
]
pgcopy = "examples/dump.pgcopy"
hunter = ElephantHunter(columns, pgcopy, rows_per_batch=8192)

for batch in hunter.stream():
    print(bytes(batch))

print("Columns:", hunter.num_columns)
print("Total rows:", hunter.total_rows)
print("Finished:", hunter.is_finished)
print(hunter)
