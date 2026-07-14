from dataclasses import dataclass


@dataclass
class Flags:
    bytewidth: int
    flag_id: int


class BOOLFLAGS(Flags):
    ...


class FLOAT32FLAGS(Flags):
    ...


class FLOAT64FLAGS(Flags):
    ...


class INT8FLAGS(Flags):
    ...


class INT16FLAGS(Flags):
    ...


class INT32FLAGS(Flags):
    ...


class INT64FLAGS(Flags):
    ...


class UINT8FLAGS(Flags):
    ...


class UINT16FLAGS(Flags):
    ...


class UINT32FLAGS(Flags):
    ...


class UINT64FLAGS(Flags):
    ...


SOFFSET = INT32FLAGS
UOFFSET = UINT32FLAGS
VOFFSET = UINT16FLAGS


def unpack(
    flag_id: int,
    buf: bytearray,
    head: int,
    value: bool | float | int,
): ...


def pack(
    flag_id: int,
    buf: bytearray,
    head: int,
    value: bool | float | int,
): ...
