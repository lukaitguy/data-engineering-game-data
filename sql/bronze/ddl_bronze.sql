/*
===============================================================================
DDL Script: Create Bronze Tables
===============================================================================
Script Purpose:
    This script creates tables in the 'bronze' schema, dropping existing tables 
    if they already exist.
	  Run this script to re-define the DDL structure of 'bronze' Tables
===============================================================================
*/
use GolfRival_DataWarehouse
IF OBJECT_ID('bronze.events', 'U') IS NOT NULL
	DROP TABLE bronze.events;
GO

CREATE TABLE bronze.events(
	id NVARCHAR(100),
	timestamp NVARCHAR(100),
	event_type NVARCHAR(100),
	user_id NVARCHAR(100),
	event_data NVARCHAR(MAX)
)

IF OBJECT_ID('bronze.maps', 'U') IS NOT NULL
	DROP TABLE bronze.maps
GO

CREATE TABLE bronze.maps(
	id NVARCHAR(100),
	name NVARCHAR(50)
)