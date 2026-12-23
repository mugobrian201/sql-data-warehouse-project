/* 
---------------------------------------------------------------------
---------------------------------------------------------------------
Create Database and Schemas
---------------------------------------------------------------------
---------------------------------------------------------------------
Script Purpose ; 
	It creates a new database 'DataWarehouse', but first checking if it does exist
	If it already exists, the db is dropped and recreated
	3 Schemas are also created ; 'bronze' 'silver' and 'gold'
NOTE;
	Running the script drops the entire 'DataWarehouse' db if it does exist
	It will result to all data in the db to be deleted permanently
	Important to have a backup before running the scripts below
*/





-- Switching to master
USE master;
GO

-- Drop and recreate the 'DataWarehouse' database
-- Good for checking first if the db does exist
IF EXISTS (SELECT 1 FROM sys.databases WHERE name = 'DataWarehouse')
BEGIN
	ALTER DATABASE DataWarehouse SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
	DROP DATABASE DataWarehouse;
END;
GO

-- Create Database 'DataWarehouse'
-- NOTE ; Before creating a new db, first switch to master (You can type 'USE master' to switch to it)
CREATE DATABASE DataWarehouse;
GO

-- You can choose the DataWarehouse db above or type 'USE DataWarehouse' to switch to it
USE DataWarehouse;
GO
-- Creating a schema for each layer (in object explorer inside 'Security')
CREATE SCHEMA bronze;
GO

CREATE SCHEMA silver;
GO

CREATE SCHEMA gold;
GO

-- NOTE ; When working with multiple SQL statements, GO can be used to separate batches 
