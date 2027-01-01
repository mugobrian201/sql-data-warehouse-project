/* 
=========================================================================================================================
DDL Script : Create Silver Tables
=========================================================================================================================
Script Purpose :
  This Script creates tables in the 'silver' schema, dropping existing tables if they already exist
  Run this script to re-define the DDL structure of 'silver' Tables
==========================================================================================================================
*/

-- Create SQL DDL scripts for all CSV tables 
-- Need to create 6 tables in this case
--	NOTE : IN THIS, I HAVE PASTED THE PREVIOUS CODE I USED IN 'BUILDING THE BRONZE LAYER' AND REPLACED IT WITH 'SILVER'
-- NOTE : METADATA COLUMNS (Extra columns added by Data Engineers that do not originate from the source data)
	-- eg 1. create_date ; Shows the record's load timestamp
	-- 2. update_date; Shows the record's laste update timestamp
	-- 3. source_system ; Shows the origin system of the record
	-- 4. file_location ; shows the file source of the record


-- Always good to build a t-SQL Logic first to check if the table(s) exists or not
IF OBJECT_ID ('silver.crm_cust_info' , 'U') IS NOT NULL
	DROP TABLE silver.crm_cust_info;
-- Table 1
CREATE TABLE silver.crm_cust_info (
	cst_id INT,
	cst_key NVARCHAR(50),
	cst_firstname NVARCHAR(50),
	cst_last_name NVARCHAR(50),
	cst_marital_status NVARCHAR(50),
	cst_gndr NVARCHAR(50),
	cst_create_date DATE,
	dwh_create_date DATETIME2 DEFAULT GETDATE() -- ADDED TO THE SILVER LAYER
);

IF OBJECT_ID ('silver.crm_prd_info' , 'U') IS NOT NULL
	DROP TABLE silver.crm_prd_info;
-- Table 2
CREATE TABLE silver.crm_prd_info (
	prd_id INT,
	cat_id NVARCHAR(50),
	prd_key NVARCHAR(50),
	prd_nm NVARCHAR(50), 
	prd_cost INT,
	prd_line NVARCHAR(50),
	prd_start_dt DATE,
	prd_end_dt DATE,
	dwh_create_date DATETIME2 DEFAULT GETDATE() -- ADDED TO THE SILVER LAYER
);

IF OBJECT_ID ('silver.crm_sales_details' , 'U') IS NOT NULL
	DROP TABLE silver.crm_sales_details;
-- Table 3
CREATE TABLE silver.crm_sales_details (
	sls_ord_num NVARCHAR(50),
	sls_prd_key NVARCHAR(50),
	sls_cust_id INT,
	sls_order_dt DATE,
	sls_ship_dt DATE,
	sls_due_dt DATE,
	sls_sales INT,
	sls_quantity INT,
	sls_price INT,
	dwh_create_date DATETIME2 DEFAULT GETDATE() -- ADDED TO THE SILVER LAYER
);

IF OBJECT_ID ('silver.erp_cust_az12', 'U') IS NOT NULL
	DROP TABLE silver.erp_cust_az12;
-- Table 4
CREATE TABLE silver.erp_cust_az12 (
	cid NVARCHAR(50), 
	bdate DATE, 
	gen NVARCHAR(50),
	dwh_create_date DATETIME2 DEFAULT GETDATE() -- ADDED TO THE SILVER LAYER
);

IF OBJECT_ID ('silver.erp_loc_a101', 'U') IS NOT NULL
	DROP TABLE silver.erp_loc_a101;
-- Table 5
CREATE TABLE silver.erp_loc_a101 (
	cid NVARCHAR(50), 
	cntry NVARCHAR(50),
	dwh_create_date DATETIME2 DEFAULT GETDATE() -- ADDED TO THE SILVER LAYER
);

IF OBJECT_ID ('silver.erp_px_cat_g1v2', 'U') IS NOT NULL
	DROP TABLE silver.erp_px_cat_g1v2;
-- Table 6
CREATE TABLE silver.erp_px_cat_g1v2 (
	id NVARCHAR(50), 
	cat NVARCHAR(50), 
	subcat NVARCHAR(50), 
	maintenance NVARCHAR(50),
	dwh_create_date DATETIME2 DEFAULT GETDATE() -- ADDED TO THE SILVER LAYER
);



