class DomainError(Exception):
    """A rule of the app said no. The message is shown to the user."""

    def __init__(self, message: str) -> None:
        super().__init__(message)
        self.message = message


class NotFound(DomainError):
    """The item does not exist or belongs to another user."""


class Conflict(DomainError):
    """The change would break the data, e.g. a duplicate or a used item."""


class RuleBroken(DomainError):
    """The input is valid JSON but breaks a rule, e.g. a wrong category kind."""


class InvalidCredentials(DomainError):
    """Wrong email or password."""
