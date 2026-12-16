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

CREATE TABLE silver.sessions (
    user_id            NVARCHAR(100)  NOT NULL,
    session_number     INT            NOT NULL,
    session_start_utc  DATETIME2(0)   NOT NULL,
    session_end_utc    DATETIME2(0)   NOT NULL,
    duration_seconds   BIGINT         NOT NULL,
    device_os          NVARCHAR(20)   NULL,      
    ping_count         INT            NOT NULL,
    create_date  DATETIME2(0)   	  DEFAULT GETDATE()
        CONSTRAINT DF_silver_sessions_load_date DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_silver_sessions
        PRIMARY KEY (user_id, session_number),

    CONSTRAINT CK_silver_sessions_times
        CHECK (session_end_utc >= session_start_utc),
    CONSTRAINT CK_silver_sessions_duration
        CHECK (duration_seconds >= 0),
    CONSTRAINT CK_silver_sessions_pings
        CHECK (ping_count >= 1),
    CONSTRAINT CK_silver_sessions_device_os
        CHECK (device_os IN ('iOS', 'Android'))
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
