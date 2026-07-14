
from enum import IntEnum


class Oid(IntEnum):
    _BIT = 1561
    _BOOL = 1000
    _BOX = 1020
    _BPCHAR = 1014
    _BYTEA = 1001
    _CHAR = 1002
    _CIDR = 651
    _CIRCLE = 719
    _DATE = 1182
    _FLOAT4 = 1021
    _FLOAT8 = 1022
    _INET = 1041
    _INT2 = 1005
    _INT4 = 1007
    _INT8 = 1016
    _INTERVAL = 1187
    _JSON = 199
    _JSONB = 3807
    _LINE = 629
    _LSEG = 1018
    _MACADDR = 1040
    _MACADDR8 = 775
    _MONEY = 791
    _NUMERIC = 1231
    _OID = 1028
    _PATH = 1019
    _POINT = 1017
    _POLYGON = 1027
    _TEXT = 1009
    _TIME = 1183
    _TIMESTAMP = 1115
    _TIMESTAMPTZ = 1185
    _TIMETZ = 1270
    _TSQUERY = 3645
    _TSVECTOR = 3643
    _UUID = 2951
    _VARBIT = 1563
    _VARCHAR = 1015
    _XML = 143
    ATTNAME = 19
    BIT = 1560
    BOOL = 16
    BOX = 603
    BPCHAR = 1042
    BYTEA = 17
    CHAR = 18
    CIDR = 650
    CIRCLE = 718
    DATE = 1082
    FLOAT4 = 700
    FLOAT8 = 701
    INET = 869
    INT2 = 21
    INT4 = 23
    INT8 = 20
    INTERVAL = 1186
    JSON = 114
    JSONB = 3802
    LINE = 628
    LSEG = 601
    MACADDR = 829
    MACADDR8 = 774
    MONEY = 790
    NUMERIC = 1700
    OID = 26
    PATH = 602
    POINT = 600
    POLYGON = 604
    TEXT = 25
    TIME = 1083
    TIMESTAMP = 1114
    TIMESTAMPTZ = 1184
    TIMETZ = 1266
    TSQUERY = 3615
    TSVECTOR = 3614
    UUID = 2950
    VARBIT = 1562
    VARCHAR = 1043
    XML = 142


OID_TYPE: dict
INTERNAL_TYPE: dict


def item_size(oid: int): ...
