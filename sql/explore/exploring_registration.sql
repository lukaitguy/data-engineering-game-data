use GolfRival_DataWarehouse

SELECT
	user_id, 
	DATEADD(SECOND, TRY_CAST([timestamp] AS BIGINT), CAST('1970-01-01' AS DATETIME2)) AS event_time, 
	event_data 
FROM bronze.events
WHERE event_type = 'registration' and user_id = '0d6d4b4d-940d-4f1e-bf74-7af490b1c902'

SELECT
*
FROM(
SELECT
	user_id,
	DATEADD(SECOND, TRY_CAST([timestamp] AS BIGINT), CAST('1970-01-01' AS DATETIME2)) AS event_time,
	COALESCE(JSON_VALUE(event_data, '$.country'), 'Unknown') AS country,
	JSON_VALUE(event_data, '$.device_os') AS device_os,
	JSON_VALUE(event_data, '$.username') AS username
FROM bronze.events
WHERE event_type = 'registration'
)t WHERE device_os IS NULL

SELECT COUNT(*), user_id
FROM bronze.events
WHERE event_type = 'registration'
GROUP BY user_id
HAVING COUNT(*) > 1 OR user_id IS NULL

SELECT DISTINCT 
	JSON_VALUE(event_data, '$.device_os') AS country
FROM bronze.events
WHERE event_type = 'registration'

SELECT
*
FROM(
SELECT
	JSON_VALUE(event_data, '$.username') AS username
FROM bronze.events
WHERE event_type = 'registration')t
WHERE username != TRIM(username)

/*Main query*/
INSERT INTO silver.users (
	user_id,
	timestamp,
	country,
	device_os,
	username
)
SELECT
	user_id,
	DATEADD(SECOND, TRY_CAST([timestamp] AS BIGINT), CAST('1970-01-01' AS DATETIME2)) AS event_time,
	COALESCE(JSON_VALUE(event_data, '$.country'), 'n/a') AS country,
	COALESCE(JSON_VALUE(event_data, '$.device_os'), 'n/a') AS device_os,
	JSON_VALUE(event_data, '$.username') AS username
FROM(
SELECT
*,
ROW_NUMBER() OVER(PARTITION BY user_id ORDER BY timestamp DESC) as flag_last
FROM bronze.events
WHERE event_type = 'registration')t
WHERE flag_last = 1
