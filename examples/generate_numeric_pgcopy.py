"""Generate the NUMERIC[] pgcopy fixture used by numeric_regression.py.

Standalone: encodes Postgres ``COPY ... TO STDOUT (FORMAT BINARY)`` bytes for
NUMERIC values by hand, so it needs no live database and no pgpack dependency.

Produces ``examples/binary/numeric_array.pgcopy`` - a NUMERIC[] column with one
row whose array packs several multi-group values back-to-back in a single
buffer. That layout is exactly where a cursor-advance bug in numeric_codec
would corrupt the 2nd and later elements (the 0.2.7 P1 fix).

The scalar fixture ``examples/binary/numeric.pgcopy`` is committed separately
and is NOT regenerated here (a real dump may carry a different ``dscale`` than
this minimal encoder emits, though both decode to the same value).
"""

import struct
from decimal import Decimal

NUMERIC_POS = 0x0000
NUMERIC_NEG = 0x4000
NUMERIC_NAN = 0xC000

NUMERIC_OID = 1700  # pg_type OID of NUMERIC

HEADER = b"PGCOPY\n\xff\r\n\x00" + struct.pack(">i", 0) + struct.pack(">i", 0)
TRAILER = struct.pack(">h", -1)


def encode_numeric_body(value: str) -> bytes:
    """Encode one NUMERIC value into its pgcopy field body (no length prefix)."""

    if value == "NaN":
        return struct.pack(">hhHH", 0, 0, NUMERIC_NAN, 0)

    number = Decimal(value)
    sign_bit = NUMERIC_NEG if number < 0 else NUMERIC_POS
    number = abs(number)
    _, digits, exponent = number.as_tuple()
    digit_str = "".join(map(str, digits))

    if exponent >= 0:
        int_str = digit_str + "0" * exponent
        frac_str = ""
        dscale = 0
    else:
        dscale = -exponent
        if len(digit_str) <= dscale:
            digit_str = "0" * (dscale - len(digit_str)) + digit_str
        int_str = digit_str[: len(digit_str) - dscale]
        frac_str = digit_str[len(digit_str) - dscale :]

    int_str = int_str.lstrip("0") or "0"

    int_part = int_str
    if len(int_part) % 4:
        int_part = "0" * (4 - len(int_part) % 4) + int_part

    frac_part = frac_str
    if len(frac_part) % 4:
        frac_part = frac_part + "0" * (4 - len(frac_part) % 4)

    int_groups = len(int_part) // 4
    groups = [int(int_part[i : i + 4]) for i in range(0, len(int_part), 4)]
    groups += [int(frac_part[i : i + 4]) for i in range(0, len(frac_part), 4)]

    weight = int_groups - 1
    while groups and groups[0] == 0 and weight > 0:
        groups.pop(0)
        weight -= 1
    while groups and groups[-1] == 0:
        groups.pop()

    if int_str == "0" and not frac_str.strip("0"):
        groups, weight = [], 0

    body = struct.pack(">hhHH", len(groups), weight, sign_bit, dscale)
    for group in groups:
        body += struct.pack(">h", group)
    return body


def _field(body: bytes) -> bytes:
    return struct.pack(">i", len(body)) + body


def encode_numeric_array(values: list[str]) -> bytes:
    """Encode a one-dimensional NUMERIC[] value into its pgcopy field body."""

    array = struct.pack(">iii", 1, 0, NUMERIC_OID)  # ndim, has_null, elem oid
    array += struct.pack(">ii", len(values), 1)  # dim size, lower bound
    for value in values:
        array += _field(encode_numeric_body(value))
    return array


def write_array(path: str, arrays: list[list[str]]) -> None:
    out = bytearray(HEADER)
    for values in arrays:
        out += struct.pack(">h", 1)  # one field per row
        out += _field(encode_numeric_array(values))
    out += TRAILER
    with open(path, "wb") as file:
        file.write(out)


if __name__ == "__main__":
    # Array: several multi-group values packed in one buffer (P1 regression).
    # The NaN element in the middle exercises the guard branch's cursor skip:
    # if it advanced the cursor wrong, the values after it would be corrupted.
    write_array(
        "examples/binary/numeric_array.pgcopy",
        [["123456789", "-99999", "NaN", "7"]],
    )
    print("wrote examples/binary/numeric_array.pgcopy")
