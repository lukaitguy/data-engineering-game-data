use GolfRival_DataWarehouse

/*
===============================================================================
DDL Script: Create Silver Tables
===============================================================================
Script Purpose:
    This script creates tables in the 'silver' schema, dropping existing tables 
    if they already exist.
	  Run this script to re-define the DDL structure of 'bronze' Tables
===============================================================================
*/

GO

IF OBJECT_ID('silver.users', 'U') IS NOT NULL
	DROP TABLE silver.users

GO

CREATE TABLE silver.users (
	user_id NVARCHAR(50),
	timestamp DATETIME2,
	country NVARCHAR(5),
	device_os NVARCHAR(10),
	username NVARCHAR(30),
	create_date DATETIME2 DEFAULT GETDATE()
);

IF OBJECT_ID('silver.sessions', 'U') IS NOT NULL
	DROP TABLE silver.sessions

GO

CREATE TABLE silver.sessions(
	user_id NVARCHAR(50),
	timestamp DATETIME2,
	state NVARCHAR(50),
	device_os NVARCHAR(10),
	create_date DATETIME2 DEFAULT GETDATE()
);

IF OBJECT_ID('silver.match_start', 'U') IS NOT NULL
	DROP TABLE silver.match_start

GO

CREATE TABLE silver.match_start(
	user_id NVARCHAR(50),
	timestamp DATETIME2,
	map_id NVARCHAR(50),
	opponent_id NVARCHAR(50),
	create_date DATETIME2 DEFAULT GETDATE()
);

IF OBJECT_ID('silver.match_finish', 'U') IS NOT NULL
	DROP TABLE silver.match_finish

GO

CREATE TABLE silver.match_finish(
	user_id NVARCHAR(50),
	timestamp DATETIME2,
	map_id NVARCHAR(50),
	opponent_id NVARCHAR(50),
	outcome FLOAT,
	create_date DATETIME2 DEFAULT GETDATE()
);
