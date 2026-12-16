use GolfRival_DataWarehouse

/*
Clearing silver.users
*/
TRUNCATE TABLE silver.users;

GO
/* 
Inserting silver.users 
*/
INSERT INTO silver.users (
	user_id,
	timestamp,
	country,
	device_os,
	username
)
SELECT
	user_id,
	DATEADD(MILLISECOND, TRY_CAST([timestamp] AS BIGINT), CAST('1970-01-01' AS DATETIME2)) AS event_time,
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
