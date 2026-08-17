from elephant_hunter import ElephantConnect, Connector


# Connector to Postgres
connector = Connector(
    host="...",  # postgres host
    dbname="...",  # postgres database
    user="...",  # postgres user
    password="...",  # postgres password  # noqa: S106
    port=5432,  # postgres port
)

# Connector to Clickhouse
clickhouse = Connector(
    host="...",  # clickhouse host
    dbname="",  # clickhouse schema (can be left blank)
    user="...",  # clickhouse user
    password="...",  # clickhouse password  # noqa: S106
    port=9000,  # clickhouse port (not used in ElephantConnect)
)

econn = ElephantConnect(connector, clickhouse)
print("Clickhouse connection mode is", econn._clickhouse_mode)

hunter = econn.to_clickhouse(
        clickhouse_table="default.test_table",
        query="select 1 as num",  # query for postges
        # table_name=...  # or the fully qualified name of the table/view with schema and quotes.  # noqa: E501
)
print(hunter)
