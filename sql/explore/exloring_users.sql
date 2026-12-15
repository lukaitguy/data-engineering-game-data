use GolfRival_DataWarehouse


SELECT
*
FROM(
SELECT
	id,
	user_id,
	timestamp,
	JSON_VALUE(event_data, '$.state') AS state,
	JSON_VALUE(event_data, '$.device_os') AS device_os
FROM bronze.events
WHERE event_type = 'session_ping')t
WHERE user_id = 'ae034bd0-3925-4259-b641-44d013a77d18'

SELECT
*
FROM(
SELECT
	id,
	user_id,
	DATEADD(SECOND, TRY_CAST([timestamp] AS BIGINT), CAST('1970-01-01' AS DATETIME2)) AS event_time,
	JSON_VALUE(event_data, '$.map_id') AS map_id,
	JSON_VALUE(event_data, '$.opponent_id') AS opponent_id
FROM bronze.events
WHERE event_type = 'match_start'
)t
WHERE user_id = 'ae034bd0-3925-4259-b641-44d013a77d18'
ORDER BY event_time

SELECT
*
FROM(
SELECT
	id,
	user_id,
	DATEADD(SECOND, TRY_CAST([timestamp] AS BIGINT), CAST('1970-01-01' AS DATETIME2)) AS event_time,
	JSON_VALUE(event_data, '$.map_id') AS map_id,
	JSON_VALUE(event_data, '$.opponent_id') AS opponent_id,
	JSON_VALUE(event_data, '$.outcome') AS outcome
FROM bronze.events
WHERE event_type = 'match_finish'
)t 
WHERE user_id = 'ae034bd0-3925-4259-b641-44d013a77d18'
ORDER BY event_time