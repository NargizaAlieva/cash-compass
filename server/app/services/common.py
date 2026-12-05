from app.domain.errors import NotFound


def found[T](item: T | None, message: str) -> T:
    """The item, or NotFound if the repository did not find it for this user."""
    if item is None:
        raise NotFound(message)
    return item
