/* 
================================================================================================================
Stored Procedure : Load Bronze Layer (Source -> Bronze)
================================================================================================================
Script Purpose :
  It loads data into the 'bronze' schema from external CSV Files.
  It performs the following actions:
  - Truncates the bronze tables before loading the data.
  - Uses the 'BULK INSERT' command to load data from CSV files to bronze tables

Parameters:
  None.
This stored procedure does not accept any parameters or return any values.

Usage Example:
  EXEC bronze.load_bronze;
================================================================================================================
*/


-- SAVING THE SCRIPTS BELOW INSIDE A STORED PR0CEDURE
CREATE OR ALTER PROCEDURE bronze.load_bronze AS 
BEGIN
	DECLARE @start_time DATETIME, @end_time DATETIME, @batch_start_time DATETIME, @batch_end_time DATETIME;
	BEGIN TRY
		SET @batch_start_time = GETDATE();
		PRINT '===================================================================='
		PRINT 'Loading THE BRONZE LAYER';
		PRINT '===================================================================='
	
		PRINT '===================================================================='
		PRINT 'LOADING THE CRM TABLES';
		PRINT '===================================================================='

		SET @start_time = GETDATE();
		PRINT '>> Truncating Table : bronze.crm_cust_info'
		-- Truncate First (FULL LOAD)
		TRUNCATE TABLE bronze.crm_cust_info;
		-- Developing SQL Load Scripts
		-- BULK INSERT METHOD - It loads massive amounts of data very quickly from files eg CSV files, directly into the db
		-- Table 1
		PRINT '>> Inserting Data into Table : bronze.crm_cust_info'
		BULK INSERT bronze.crm_cust_info
		FROM 'C:\Users\LENOVO\Documents\SQL Server Management Studio 22\MySQL Practice\SQL Files\SQL DWH PROJECT\SQL DATA WAREHOUSE PROJECT\datasets\source_crm\cust_info.csv'
		WITH (
			FIRSTROW = 2, -- Skips the header column
			FIELDTERMINATOR = ',', -- Explicit column delimiter
			TABLOCK -- Minimizes logging and speeds up loads on a Bronze staging/landing table
		);
		-- NOTE ; IF YOU BULK INSERT MORE THAN ONCE, YOU WILL CREATE DUPLICATES 
		-- (SOLN IF YOU MAKE THE ERROR; TRUNCATE BEFORE THE BULK INSERT; QUICKLY DELETE ALL ROWS FROM A TABLE, RESETTING IT TO AN EMPTY STATE)
		SET @end_time = GETDATE();
		PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds'; 
		PRINT '>> -----------';

		SET @start_time = GETDATE();
		-- Truncate First (FULL LOAD)
		PRINT '>> Truncating Table : bronze.crm_prd_info'
		TRUNCATE TABLE bronze.crm_prd_info;
		-- Table 2
		PRINT '>> Inserting Data into Table : bronze.crm_prd_info'
		BULK INSERT bronze.crm_prd_info
		FROM 'C:\Users\LENOVO\Documents\SQL Server Management Studio 22\MySQL Practice\SQL Files\SQL DWH PROJECT\SQL DATA WAREHOUSE PROJECT\datasets\source_crm\prd_info.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds'; 
		PRINT '>> -----------';

		SET @start_time = GETDATE();
		PRINT '>> Truncating Table : crm_sales_details'
		-- Truncate First (FULL LOAD)
		TRUNCATE TABLE bronze.crm_sales_details;
		-- Table 3
		PRINT '>> Inserting Data into Table : crm_sales_details'
		BULK INSERT bronze.crm_sales_details
		FROM 'C:\Users\LENOVO\Documents\SQL Server Management Studio 22\MySQL Practice\SQL Files\SQL DWH PROJECT\SQL DATA WAREHOUSE PROJECT\datasets\source_crm\sales_details.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds' ;
		PRINT '>> -----------';



	
	
		PRINT '===================================================================='
		PRINT 'LOADING THE ERP TABLES';
		PRINT '===================================================================='

		SET @start_time = GETDATE();
		PRINT '>> Truncating Table : bronze.erp_cust_az12'
		-- Truncate First (FULL LOAD)
		TRUNCATE TABLE bronze.erp_cust_az12;
		-- Table 4
		PRINT '>> Inserting Data into Table : bronze.erp_cust_az12'
		BULK INSERT bronze.erp_cust_az12
		FROM 'C:\Users\LENOVO\Documents\SQL Server Management Studio 22\MySQL Practice\SQL Files\SQL DWH PROJECT\SQL DATA WAREHOUSE PROJECT\datasets\source_erp\cust_az12.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds'; 
		PRINT '>> -----------';

		SET @start_time = GETDATE();
		PRINT '>> Truncating Table : bronze.erp_loc_a101'
		-- Truncate First (FULL LOAD)
		TRUNCATE TABLE bronze.erp_loc_a101;
		-- Table 5
		PRINT '>> Inserting Data into Table : bronze.erp_loc_a101'
		BULK INSERT bronze.erp_loc_a101
		FROM 'C:\Users\LENOVO\Documents\SQL Server Management Studio 22\MySQL Practice\SQL Files\SQL DWH PROJECT\SQL DATA WAREHOUSE PROJECT\datasets\source_erp\loc_a101.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds'; 
		PRINT '>> -----------';


		SET @start_time = GETDATE();
		PRINT '>> Truncating Table : bronze.erp_px_cat_g1v2'
		-- Truncate First (FULL LOAD)
		TRUNCATE TABLE bronze.erp_px_cat_g1v2;
		-- Table 6
		PRINT '>> Inserting Data into Table : bronze.erp_px_cat_g1v2'
		BULK INSERT bronze.erp_px_cat_g1v2
		FROM 'C:\Users\LENOVO\Documents\SQL Server Management Studio 22\MySQL Practice\SQL Files\SQL DWH PROJECT\SQL DATA WAREHOUSE PROJECT\datasets\source_erp\px_cat_g1v2.csv'
		WITH (
			FIRSTROW = 2,
			FIELDTERMINATOR = ',',
			TABLOCK
		);
		SET @end_time = GETDATE();
		PRINT '>> Load Duration: ' + CAST(DATEDIFF(second, @start_time, @end_time) AS NVARCHAR) + ' seconds'; 
		PRINT '>> -----------';

		SET @batch_end_time = GETDATE();
		PRINT '========================================================================='
		PRINT 'Loading Bronze Layer is Completed';
		PRINT '   Total Load Duration: ' + CAST(DATEDIFF(SECOND, @batch_start_time, @batch_end_time) AS NVARCHAR) + ' secconds';
	END TRY
	BEGIN CATCH
		PRINT '========================================================================='
		PRINT 'ERROR OCCURRED DURING LOADING BRONZE LAYER'
		PRINT 'Error Message' + ERROR_MESSAGE();
		PRINT 'Error Message' + CAST(ERROR_NUMBER() AS NVARCHAR);
		PRINT 'Error Message' + CAST(ERROR_STATE() AS NVARCHAR);
		PRINT '========================================================================='
	END CATCH
END
-- The above scripts will be used frequently
-- Good to save frequently used SQL Code in stored procedures in a database

-- Test if my SP has been creted
EXEC bronze.load_bronze
-- Easier than running each script for each table 
-- NOTE; When running ETL Scripts, add prints to track execution, debug issues and understand its flow

-- NOTE ; Add TRY ... CATCH to ensure error handling, data integrity, and issue logging for easier debugging
-- SQL runs the TRY block, and if it fails, it runs the CATCH block to handle the error
-- NOTE ; Track ETL Duration (to help identify bottlenecks, optimize performance, monitor trends and detect issues)
