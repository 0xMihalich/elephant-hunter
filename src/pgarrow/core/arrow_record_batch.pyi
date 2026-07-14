from .pgcopy.extractor import PGExtractor


def create_record_batch(pgcopy_extractor: PGExtractor) -> bytearray: ...
