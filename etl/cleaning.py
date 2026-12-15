from dataclasses import field
import json

from app.db import connection
from datetime import datetime, timezone

QUERY_USERS = """
    SELECT id, user_id, timestamp, event_data
    FROM bronze.events
    WHERE event_type = 'registration'
"""
QUERY_SESSION_PINGS = """
    SELECT id, user_id, timestamp, event_data
    FROM bronze.events
    WHERE event_type = 'session_ping'
"""
QUERY_MATCH_START = """
    SELECT id, user_id, timestamp, event_data
    FROM bronze.events
    WHERE event_type = 'match_start'
"""
QUERY_MATCH_FINISH = """
    SELECT id, user_id, timestamp, event_data
    FROM bronze.events
    WHERE event_type = 'match_finish'
"""
## -- USERS --
REQUIRED_FIELDS = ["country", "device_os", "username"]
VALID_DEVICES = ['iOS', 'Android']

def parse_event_data(raw):
    if isinstance(raw, dict):
        return raw
    try:
        data = json.loads(raw)
    except (TypeError, json.JSONDecodeError):
        return None
    return data if isinstance(data, dict) else None

def has_required_fields(data):
    return all(
        data.get(field) is not None and str(data.get(field)).strip() != ""
        for field in REQUIRED_FIELDS
    )

def validate_row(row):
    if not row.get("user_id"):
        return None
    
    ts = unix_to_datetime(row.get("timestamp"))
    if ts is None:
        return None

    data = parse_event_data(row.get("event_data"))
    if data is None or not has_required_fields(data):
        return None

    if not is_valid_device(data.get("device_os")):
        return None
        
    return ts,row

def is_valid_device(device):
    return device in VALID_DEVICES

def unix_to_datetime(ts):
    time = int(ts)
    return datetime.fromtimestamp(time).strftime('%Y-%m-%d %H:%M:%S')

def get_valid_users(rows):
    earliest = {}

    for row in rows:
        result = validate_row(row)
        if result is None: continue

        ts, valid_row = result
        user_id = valid_row.get("user_id")

        if user_id not in earliest or ts < earliest[user_id][0]:
            earliest[user_id] = (ts, valid_row)

        return [row for __, row in earliest.values()]

