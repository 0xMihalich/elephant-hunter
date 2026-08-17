from pyarrow import ipc


with open("examples/dump.arrow", "rb") as stream:
    with ipc.open_stream(stream) as reader:
        print("Schema:", reader.schema)
        print("-" * 4)
        for batch in reader:
            print("Batch:", batch)
