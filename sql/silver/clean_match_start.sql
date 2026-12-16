
--1. Check user id is not null

--2. Check map id and opponent id is not null

--3. Check if there is duplicate ids

INSERT INTO 
silver.match_start
(
	user_id,
	timestamp,
	map_id,
	opponent_id
)
SELECT
	user_id,
	DATEADD(SECOND, TRY_CAST([timestamp] AS BIGINT), CAST('1970-01-01' AS DATETIME2)) AS event_time,
	JSON_VALUE(event_data, '$.map_id') as map_id,
	JSON_VALUE(event_data, '$.opponent_id') as opponent_id
FROM 
(
	SELECT
	*,
	ROW_NUMBER() OVER(PARTITION BY id ORDER BY timestamp DESC) as flag_last
	FROM
	bronze.events
	WHERE event_type = 'match_start'
)t
WHERE flag_last = 1 
AND user_id IS NOT NULL
AND JSON_VALUE(event_data, '$.map_id') IS NOT NULL
AND JSON_VALUE(event_data, '$.opponent_id') IS NOT NULL

