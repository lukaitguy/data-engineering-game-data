use GolfRival_DataWarehouse

--1. Check user id is not null
--2. Check duplicate ids of event
--3. Check map id, opponent id is not nulls
--4. Check outcome is in the right range (0.0, 0.5, 1.0) and not null
GO

SELECT
id,
COUNT(*)
FROM bronze.events
GROUP BY id
HAVING COUNT(*) >1

SELECT
*
FROM(
SELECT
	id,
	timestamp,
	event_type,
	user_id,
	JSON_VALUE(event_data, '$.map_id') as map_id,
	JSON_VALUE(event_data, '$.opponent_id') as opponent_id,
	JSON_VALUE(event_data, '$.outcome') as outcome
FROM bronze.events
WHERE event_type = 'match_finish')t
WHERE outcome NOT IN (0.0, 0.5, 1.0)