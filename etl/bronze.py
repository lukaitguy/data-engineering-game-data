import json
from pathlib import Path
from app.db import connection
import sys
import time
import pyodbc

BATCH_SIZE = 1000

EVENTS_FILE = Path("source_data/events.jsonl")
MAPS_FILE = Path("source_data/maps.jsonl")

INSERT_EVENTS = """
INSERT INTO bronze.events(id, [timestamp], event_type, user_id, event_data)
VALUES (?, ?, ?, ?, ?)
"""

INSERT_MAPS = """
INSERT INTO bronze.maps(id, name)
VALUES (?, ?)
"""

EVENTS_INPUT_SIZES = [
    (pyodbc.SQL_WVARCHAR, 100, 0),   # id
    (pyodbc.SQL_WVARCHAR, 100, 0),   # timestamp
    (pyodbc.SQL_WVARCHAR, 100, 0),   # event_type
    (pyodbc.SQL_WVARCHAR, 100, 0),   # user_id
    (pyodbc.SQL_WVARCHAR, 0, 0),     # event_data
]

MAPS_INPUT_SIZES = [
    (pyodbc.SQL_WVARCHAR, 100, 0),   # id
    (pyodbc.SQL_WVARCHAR, 50, 0),   # name
]

def to_text(value):
    return None if value is None else str(value)

def map_events(rec):
    event_data = rec.get("event_data")
    return (
        to_text(rec.get("id")),
        to_text(rec.get("timestamp")),
        to_text(rec.get("event_type")),
        to_text(rec.get("user_id")),
        json.dumps(event_data, ensure_ascii=False) if event_data is not None else None,
    )

def map_maps(rec):
    return (
        to_text(rec.get("id")),
        to_text(rec.get("name")),
    )

TABLES = [
    {
        "table": "bronze.events",
        "file": EVENTS_FILE,
        "insert": INSERT_EVENTS,
        "mapper": map_events,
        "input_sizes": EVENTS_INPUT_SIZES,
    },
    {
        "table": "bronze.maps",
        "file": MAPS_FILE,
        "insert": INSERT_MAPS,
        "mapper": map_maps,
        "input_sizes": MAPS_INPUT_SIZES,
    }
]
#File reading
def read_batches(path, mapper, batch_size):
    batch = []
    with open(path, "r", encoding="utf-8") as f:
        for line_no, line in enumerate(f, start=1):
            line = line.strip()
            if not line:
                continue
            try:
                batch.append(mapper(json.loads(line)))
            except (json.JSONDecodeError, KeyError) as e:
                raise ValueError(f"Error parsing line {line_no}: {e}") from e

            if len(batch) >= batch_size:
                yield batch
                batch = []
    if batch:
        yield batch

def load_table(conn, cfg):
    table, path = cfg["table"], cfg["file"]
    if not path.is_file():
        raise FileNotFoundError(f"File not found: {path.resolve()}")
    print(f">> Loading {table} from {path}")
    start = time.perf_counter()
    cur = conn.cursor()
    try:
        cur.execute(f"TRUNCATE TABLE {table}")

        cur.fast_executemany = True
        cur.setinputsizes(cfg["input_sizes"])

        total = 0
        for batch in read_batches(path, cfg["mapper"], BATCH_SIZE):
            cur.executemany(cfg["insert"], batch)
            total += len(batch)
            print(f" {total} rows inserted...")
        conn.commit()
    except Exception as e:
        conn.rollback()
        raise e
    finally:
        cur.close()

    print(f" Done: {total} rows in {time.perf_counter() - start:.2f} seconds")
    return total


def main():
    if len(sys.argv) == 3:
        TABLES[0]["file"] = Path(sys.argv[1])
        TABLES[1]["file"] = Path(sys.argv[2])

    print("=" * 60)
    print("Ingesting data into SQL Server")
    print("=" * 60)
    start = time.perf_counter()

    try:
        with connection() as conn:
            for cfg in TABLES:
                load_table(conn, cfg)
    except Exception as e:
        print(f"Error: {e}")
        sys.exit(1)

    print("=" * 60)
    print(f"Total time: {time.perf_counter() - start:.2f} seconds")
    print("=" * 60)

if __name__ == "__main__":
    main()
