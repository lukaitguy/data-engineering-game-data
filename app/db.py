import os
from contextlib import contextmanager
from pathlib import Path

import pyodbc
from dotenv import load_dotenv

load_dotenv(Path(__file__).resolve().parent.parent / ".env")

def _require(name: str) -> str:
    value = os.getenv(name)
    if not value:
        raise RuntimeError(f"Missing environment variable: {name}")
    return value


CONNECTION_STRING = (
    f"DRIVER={{{_require('DB_DRIVER')}}};"
    f"SERVER={_require('DB_SERVER')};"
    f"DATABASE={_require('DB_NAME')};"
    "Trusted_Connection=yes;"
    "TrustServerCertificate=yes;"
)


def get_connection(autocommit: bool = False) -> pyodbc.Connection:
    return pyodbc.connect(CONNECTION_STRING, autocommit=autocommit)


@contextmanager
def connection(autocommit: bool = False):
    conn = get_connection(autocommit)
    try:
        yield conn
    finally:
        conn.close()