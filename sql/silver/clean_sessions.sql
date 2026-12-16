/* =====================================================================
   Load: silver.sessions  (full reload: TRUNCATE + INSERT)
   Source: bronze.events, event_type = 'session_ping'

   Sessions are built ONLY from the time gaps between pings of the
   same user. The 'state' field is not used anywhere.

   ===================================================================== */
use GolfRival_DataWarehouse
GO

DECLARE @session_gap_seconds INT = 120;   -- gap > 120 s => new session

TRUNCATE TABLE silver.sessions;

WITH

-- Step 1: PARSE - raw text -> typed values. Anything invalid becomes NULL.
parsed AS (
    SELECT
        TRY_CAST(NULLIF(TRIM(id), '') AS BIGINT)          AS event_id,
        NULLIF(TRIM(user_id), '')                          AS user_id,
        TRY_CAST(NULLIF(TRIM([timestamp]), '') AS BIGINT)  AS unix_ts,
        CASE WHEN ISJSON(event_data) = 1                   -- JSON_VALUE throws on invalid JSON
             THEN JSON_VALUE(event_data, '$.device_os')
        END                                                AS raw_device_os
    FROM bronze.events
    WHERE event_type = 'session_ping'
),

-- Step 2: CLEAN - unix seconds -> UTC datetime, standardize device_os
cleaned AS (
    SELECT
        event_id,
        user_id,
        CASE
            WHEN unix_ts BETWEEN 946684800 AND 4102444799        -- 2000-01-01 .. 2099-12-31 UTC
            THEN DATEADD(SECOND, CAST(unix_ts % 86400 AS INT),   -- + leftover seconds
                 DATEADD(DAY,    CAST(unix_ts / 86400 AS INT),   -- + whole days
                         CAST('1970-01-01' AS DATETIME2(0))))    -- from the unix epoch
        END                                                AS event_time_utc,
        CASE UPPER(TRIM(raw_device_os))
            WHEN 'IOS'     THEN 'iOS'
            WHEN 'ANDROID' THEN 'Android'
        END                                                AS device_os      -- unknown -> NULL (row is kept)
    FROM parsed
),

-- Step 3: VALIDATE + DEDUPLICATE - one row per event_id
--   exact copies                          -> kept once
--   copies that disagree on user or time  -> dropped (we can't know which one is right)
deduplicated AS (
    SELECT
        event_id,
        MAX(user_id)        AS user_id,
        MAX(event_time_utc) AS event_time_utc,
        MAX(device_os)      AS device_os
    FROM cleaned
    WHERE event_id       IS NOT NULL
      AND user_id        IS NOT NULL
      AND LEN(user_id)   <= 100                 -- must fit the silver column (NVARCHAR(100))
      AND event_time_utc IS NOT NULL
    GROUP BY event_id
    HAVING COUNT(DISTINCT user_id)        = 1
       AND COUNT(DISTINCT event_time_utc) = 1
),

-- Step 4: FLAG - does this ping start a new session?
flagged AS (
    SELECT
        *,
        CASE
            WHEN DATEDIFF_BIG(SECOND,
                     LAG(event_time_utc) OVER (PARTITION BY user_id
                                               ORDER BY event_time_utc, event_id),
                     event_time_utc) <= @session_gap_seconds
            THEN 0      -- close to the previous ping -> same session
            ELSE 1      -- gap too big, OR first ping of the user (LAG is NULL)
        END AS is_new_session
    FROM deduplicated
),

-- Step 5: NUMBER - running total of the flags = session number per user
numbered AS (
    SELECT
        *,
        SUM(is_new_session) OVER (PARTITION BY user_id
                                  ORDER BY event_time_utc, event_id
                                  ROWS UNBOUNDED PRECEDING) AS session_number
    FROM flagged
)

-- Step 6: AGGREGATE - one row per (user_id, session_number)
INSERT INTO silver.sessions (
    user_id,
    session_number,
    session_start_utc,
    session_end_utc,
    duration_seconds,
    device_os,
    ping_count
)
SELECT
    user_id,
    session_number,
    MIN(event_time_utc)                                             AS session_start_utc,
    MAX(event_time_utc)                                             AS session_end_utc,
    DATEDIFF_BIG(SECOND, MIN(event_time_utc), MAX(event_time_utc))  AS duration_seconds,
    MAX(CASE WHEN is_new_session = 1 THEN COALESCE(device_os, 'n/a') END)            AS device_os,   -- OS of the first ping
    COUNT(*)                                                        AS ping_count
FROM numbered
GROUP BY
    user_id,
    session_number;