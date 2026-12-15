/*
=============================================================
Create Database and Schemas
=============================================================
Script Purpose:
    This script creates a new database named 'GolfRival_DataWarehouse' after checking if it already exists. 
    If the database exists, it is dropped and recreated. Additionally, the script sets up three schemas 
    within the database: 'bronze', 'silver', and 'gold'.
*/
use master;

--Drop and recreate the 'GolfRival_DataWarehouse' database if it exists.
IF EXISTS(SELECT 1 FROM sys.databases WHERE name = 'GolfRival_DataWarehouse')
BEGIN
	ALTER DATABASE GolfRival_DataWarehouse SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
	DROP DATABASE GolfRival_DataWarehouse;
END;
GO

CREATE DATABASE GolfRival_DataWarehouse
GO

use GolfRival_DataWarehouse;
GO

--Create Scehemas
CREATE SCHEMA bronze;
GO

CREATE SCHEMA silver;
GO

CREATE SCHEMA gold;
GO