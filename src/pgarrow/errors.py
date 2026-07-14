class PGArrowError(Exception):
    """Base error."""


class PGArrowValueError(PGArrowError, ValueError):
    """PGArrow value error."""
