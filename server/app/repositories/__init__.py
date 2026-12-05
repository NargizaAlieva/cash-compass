"""All database queries of the server.

Routers and services ask a repository instead of writing SQL. Every query
of user data is filtered by the owner, so one user can never load another
user's rows by guessing an id.
"""
