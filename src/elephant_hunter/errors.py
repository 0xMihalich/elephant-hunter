class ElephantHunterError(Exception):
    """Base error."""


class ElephantHunterValueError(ElephantHunterError, ValueError):
    """elephant-hunter value error."""


class ElephantHunterAttributeError(ElephantHunterError, AttributeError):
    """elephant-hunter attribute error."""
