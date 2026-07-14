from pyarrow import ipc  # pip install pyarrow


with open("examples/dump.arrow", "rb") as stream:
    with ipc.open_stream(stream) as reader:
        print("Schema:", reader.schema)
        for batch in reader:
            print("Batch:", batch)
