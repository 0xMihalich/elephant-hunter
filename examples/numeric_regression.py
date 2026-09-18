from decimal import Decimal
from io import BytesIO

from pyarrow import ipc

from elephant_hunter import ElephantHunter, PGColumn, Oid


# Regression checks for the numeric_codec fixes (0.2.7).
#
# 1. Digit expansion: before the fix, the four base-10 digits of each
#    base-10000 group were all written to the same slot, so every NUMERIC
#    value decoded to garbage. The scalar dump below exercises multi-group
#    positive, negative, NaN and single-digit values.
#
# 2. Cursor advance (P1): the codec advanced pgcopy_buffer twice per value.
#    For a scalar column the scratch buffer is reloaded per value, so the bug
#    was invisible; inside an array several values share one buffer, so the
#    2nd and later elements were read from the wrong offset. The array dump
#    below packs three multi-group values in one array to catch that.
#
# NaN maps to a zeroed decimal128 (there is no NaN in Arrow decimal128), so
# the NaN input is expected to decode as Decimal("0").


def check_scalar() -> None:
    expected = [
        Decimal("123456789"),  # multi-group positive
        Decimal("-99999"),     # negative
        Decimal("0"),          # NaN -> zeroed decimal128
        Decimal("7"),          # single digit
    ]
    columns = [PGColumn("n", Oid.NUMERIC, precision=38, scale=0)]
    hunter = ElephantHunter(columns, "examples/binary/numeric.pgcopy")

    buffer = BytesIO()
    hunter.write(buffer)
    buffer.seek(0)

    with ipc.open_stream(buffer) as reader:
        table = reader.read_all()

    decoded = table.column("n").to_pylist()
    print("Scalar type:", table.schema.field("n").type)
    print("Scalar decoded:", decoded)
    assert decoded == expected, f"NUMERIC scalar regression: {decoded} != {expected}"


def check_array() -> None:
    # NaN sits between valid values: it exercises the guard-branch cursor skip
    # inside an array, where a wrong advance would corrupt the elements after
    # it. NaN maps to a zeroed decimal128, i.e. Decimal("0").
    expected = [[
        Decimal("123456789"),
        Decimal("-99999"),
        Decimal("0"),  # NaN -> zeroed decimal128
        Decimal("7"),
    ]]
    columns = [PGColumn("arr", Oid._NUMERIC, precision=38, scale=0, nested=1)]
    hunter = ElephantHunter(columns, "examples/binary/numeric_array.pgcopy")

    buffer = BytesIO()
    hunter.write(buffer)
    buffer.seek(0)

    with ipc.open_stream(buffer) as reader:
        table = reader.read_all()

    decoded = table.column("arr").to_pylist()
    print("Array type:", table.schema.field("arr").type)
    print("Array decoded:", decoded)
    assert decoded == expected, f"NUMERIC array regression: {decoded} != {expected}"


if __name__ == "__main__":
    check_scalar()
    check_array()
    print("OK")
