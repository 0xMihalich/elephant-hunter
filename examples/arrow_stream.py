from pgarrow import PGArrow, PGColumn, Oid


columns = [
    PGColumn("period", Oid.DATE),
    PGColumn("operation_guid", Oid.UUID),
    PGColumn("token", Oid.VARCHAR),
    PGColumn("score", Oid.FLOAT8),
    PGColumn("value", Oid.INT4),
]
pgcopy = "examples/dump.pgcopy"
pgarrow = PGArrow(columns, pgcopy, rows_per_batch=8192)

for batch in pgarrow.stream():
    print(bytes(batch))

print("Columns:", pgarrow.num_columns)
print("Total rows:", pgarrow.total_rows)
print("Finished:", pgarrow.is_finished)
