class ElephantHunterError(Exception):
    """Base error."""


class ElephantHunterValueError(ElephantHunterError, ValueError):
    """elephant-hunter value error."""
