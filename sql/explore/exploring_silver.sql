use GolfRival_DataWarehouse

/*registration*/
SELECT
	user_id,
	timestamp,
	JSON_VALUE(event_data, '$.country') AS country,
	JSON_VALUE(event_data, '$.device_os') AS device_os,
	JSON_VALUE(event_data, '$.username') AS username
FROM bronze.events
WHERE event_type = 'registration'

/*session ping*/
SELECT
	user_id,
	timestamp,
	JSON_VALUE(event_data, '$.state') AS state,
	JSON_VALUE(event_data, '$.device_os') AS device_os
FROM bronze.events
WHERE event_type = 'session_ping'

/*match start*/
SELECT
	user_id,
	timestamp,
	JSON_VALUE(event_data, '$.map_id') AS map_id,
	JSON_VALUE(event_data, '$.opponent_id') AS opponent_id
FROM bronze.events
WHERE event_type = 'match_start'

/*match finish*/
SELECT
	user_id,
	timestamp,
	JSON_VALUE(event_data, '$.map_id') AS map_id,
	JSON_VALUE(event_data, '$.opponent_id') AS opponent_id,
	JSON_VALUE(event_data, '$.outcome') AS outcome
FROM bronze.events
WHERE event_type = 'match_finish'

