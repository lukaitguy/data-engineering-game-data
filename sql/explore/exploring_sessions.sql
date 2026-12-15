use GolfRival_DataWarehouse


/*main quert*/
SELECT
*
FROM(
SELECT 
	user_id,
	DATEADD(SECOND, TRY_CAST([timestamp] AS BIGINT), CAST('1970-01-01' AS DATETIME2)) AS event_time,
	JSON_VALUE(event_data, '$.state') AS state,
	JSON_VALUE(event_data, '$.device_os') AS device_os
FROM
bronze.events
WHERE event_type = 'session_ping')t
WHERE user_id IS NOT NULL

SELECT DISTINCT 
	JSON_VALUE(event_data, '$.state') AS state
FROM
bronze.events
WHERE event_type = 'session_ping'

SELECT
	user_id,
	COUNT(*)
FROM bronze.events
WHERE event_type = 'session_ping'
GROUP BY user_id
HAVING COUNT(*) > 1 OR user_id IS NULL