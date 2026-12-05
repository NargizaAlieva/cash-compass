"""The rules of CashCompass in plain Python.

Nothing here knows about the database, HTTP or JSON: no sqlalchemy, no
fastapi, no pydantic, no other folder of the app. Every function takes
numbers, dates and simple objects and returns new values, so it can be
tested without a server.
"""
