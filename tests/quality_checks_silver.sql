/* 
=======================================================================================
Quality Checks
=======================================================================================
Script Purpose :
      This Script performs various quality checks for data consistency, accuracy and
      standardization across the 'silver' schemas. It includes checks for:
      - Null or duplicate primary keys
      - Unwanted spaces in string fields
      - Data Standardization and consistency
      - Invalid data ranges and orders
      - Data Consistency between related fields
Usage Notes :
      - Run these checks after loading data on the silver layer
      - Investigate and resolve any discrepancies found during the checks
======================================================================================
*/

/* ===================================================================================================================================
  TABLE 1 
  ====================================================================================================================================
*/
-- Quality of Silver ; Re-running the quality check queries from the bronze layer to verify the quality of data in the silver layer

-- Cleaning and Loading the Data
-- Trying to detect and identify any quality issues in each table before doing transformation

-- Cleaning and Loading crm_cust_info
-- QUALITY CHECK 1 : Check for Nulls or Duplicates in the Primary Key
-- Note : A Primary Key MUST be unique and not null
-- EXPECTATION : NO RESULTS
SELECT 
cst_id,
COUNT(*)
FROM silver.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*) > 1 OR cst_id IS NULL;
-- Above code shows presence of DUPLICATE KEYS ; ALSO shows there are 4 customers without primary keys


-- QUALITY CHECK 2 : Check for Unwanted spaces in string values
-- Recall that TRIM() removes leading and trailing spaces from a string
-- EXPECTATION : NO RESULTS
SELECT cst_marital_status
FROM silver.crm_cust_info
WHERE cst_marital_status != TRIM(cst_marital_status) -- If the original value != to the same value after trimming, it means there are spaces
-- cst_firstname and cst_last_name need to be trimmed to remove unwanted spaces

-- QUALITY CHECK 3 : Data Standardization & Consistency ; Check the consistency of values in low cardinality columns
-- Low Cardinality in this table is cst_marital_status and cst_gndr
-- NOTE : In our dwh, we aim to store clear and meaningful values rather than using abbreviated terms (RULE FOR THE ENTIRE PROJECT)
-- NOTE : In our dwh, we use the default value 'n/a' for missing values
SELECT  
DISTINCT cst_marital_status,
COUNT(*)
FROM silver.crm_cust_info
GROUP BY cst_marital_status

SELECT 
DISTINCT cst_gndr,
COUNT(*)
FROM silver.crm_cust_info
GROUP BY cst_gndr

-- The cst_create_date is okay, already in the date format

SELECT * FROM silver.crm_cust_info


/* ===================================================================================================================================
  TABLE 2
  ====================================================================================================================================
*/
-- Checking for Duplicates and Nulls in the primary key
select 
prd_id, 
COUNT(*)
from silver.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*) > 1 OR prd_id IS NULL
-- No duplicates or nulls in the primary key

-- For the prd_key, we have created a new column 'cat_id' from 'prd_key' that will help us join with erp_px_cat_g1v2 table 
	-- by extracting a string of values from the prd_key column, also replaced '-' with '_' for the columns from the two tables to be the same
-- Also for the prd_key, another new column has been created that will help join with the crm_sales_details table
	-- also by extracting a string of values from the prd_column
	-- There were products not in the crm_details table ie, products without any orders

-- Checking for unwanted spaces in 'prd_nm' column
SELECT prd_nm 
FROM silver.crm_prd_info
WHERE prd_nm != TRIM(prd_nm)
-- The column is okay, no need to trim

-- Check for NULLs or -ve Numbers in prd_cost column
SELECT prd_cost
from silver.crm_prd_info
WHERE prd_cost < 0 OR prd_cost IS NULL
-- 2 NULL Values, best to replace them with a 0

-- Data Standardization and Consistency
SELECT DISTINCT prd_line
from silver.crm_prd_info

-- Check for invalid Date Orders
SELECT *
FROM silver.crm_prd_info
WHERE prd_start_dt > prd_end_dt

SELECT * FROM silver.crm_prd_info

/* ===================================================================================================================================
  TABLE 3
  ====================================================================================================================================
*/
-- Checking for unwanted spaces in the primary key column
SELECT sls_ord_num
FROM silver.crm_sales_details
WHERE sls_ord_num != TRIM(sls_ord_num) 

-- Checking the primary keys that will join with other tables
SELECT *
FROM silver.crm_sales_details
WHERE sls_prd_key NOT IN (SELECT prd_key FROM silver.crm_prd_info)
-- Everything is okay

-- Checking the primary keys that will join with other tables
SELECT *
FROM silver.crm_sales_details
WHERE sls_cust_id NOT IN (SELECT cst_id FROM silver.crm_cust_info)
-- Everything is okay

-- The Order Date MUST always be earlier than the shipping Date or Due Date
SELECT *
FROM silver.crm_sales_details
WHERE sls_order_dt > sls_ship_dt OR sls_order_dt > sls_due_dt
-- Checked and they are okay

SELECT DISTINCT
sls_sales,
sls_quantity,
sls_price
FROM silver.crm_sales_details
WHERE sls_sales != sls_quantity * sls_price

SELECT * FROM silver.crm_sales_details

/* ===================================================================================================================================
  TABLE 4
  ====================================================================================================================================
*/
-- Confirming if the cid transformation is working
SELECT 
CASE WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid, 4, LEN(cid))
	ELSE cid
END cid,
bdate,
gen
FROM silver.erp_cust_az12
WHERE CASE WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid, 4, LEN(cid))
	ELSE cid
END NOT IN (SELECT DISTINCT cst_key FROM silver.crm_cust_info)

-- Checking out-of-range Dates
SELECT 
bdate
FROM silver.erp_cust_az12
WHERE bdate > GETDATE() -- GETDATE() gets the current date


-- Confirming if the values are now NULL
SELECT 
CASE WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid, 4, LEN(cid))
	ELSE cid
END cid,
CASE WHEN bdate > GETDATE() THEN NULL
	ELSE bdate
END AS bdate,
gen
FROM silver.erp_cust_az12
WHERE bdate > GETDATE()


-- Data Standardization nd Consistency
SELECT DISTINCT 
-- Needs to be only 'Male' and 'Female' only
CASE WHEN UPPER(TRIM(gen)) IN ('F', 'Female') THEN 'Female'
	WHEN UPPER(TRIM(gen)) IN ('M', 'Male') THEN 'Male'
	ELSE 'n/a'
END AS gen
FROM silver.erp_cust_az12

SELECT * FROM silver.erp_cust_az12

  /* ===================================================================================================================================
  TABLE 5
  ====================================================================================================================================
*/
-- Confirming if the transformation has worked
SELECT 
REPLACE(cid, '-', '') AS cid,
CASE WHEN TRIM(cntry) IN ('US', 'USA') THEN 'United States'
	 WHEN TRIM(cntry) = 'DE' THEN 'Germany'
	 WHEN TRIM(cntry) = '' OR cntry IS NULL THEN 'n/a'
	 ELSE TRIM(cntry)
END AS cntry
FROM silver.erp_loc_a101
WHERE REPLACE(cid, '-', '') NOT IN (SELECT cst_key FROM silver.crm_cust_info)


-- Data Standardization and Consistency
-- Comparing old country with the new transformation
SELECT DISTINCT cntry AS old_cntry,
CASE WHEN TRIM(cntry) IN ('US', 'USA') THEN 'United States'
	 WHEN TRIM(cntry) = 'DE' THEN 'Germany'
	 WHEN TRIM(cntry) = '' OR cntry IS NULL THEN 'n/a'
	 ELSE TRIM(cntry)
END AS cntry
FROM silver.erp_loc_a101
ORDER BY cntry
-- Poor quality, there are countries without abbreviation, others have, also presence of Empty and NULL strings

SELECT * FROM silver.erp_loc_a101

  /* ===================================================================================================================================
  TABLE 6
  ====================================================================================================================================
*/
SELECT id 
FROM silver.erp_px_cat_g1v2
WHERE id NOT IN (SELECT cat_id FROM silver.crm_prd_info)
-- only CO-PD not in crm_prd_info silver table

-- Data standardization & consistency
SELECT DISTINCT cat 
FROM silver.erp_px_cat_g1v2

SELECT DISTINCT subcat
FROM silver.erp_px_cat_g1v2

SELECT DISTINCT maintenance
FROM silver.erp_px_cat_g1v2

-- Checking unwanted spaces
SELECT *
FROM silver.erp_px_cat_g1v2
WHERE cat != TRIM(cat) OR subcat != TRIM(subcat) OR maintenance != TRIM(maintenance)
-- No unwanted spaces

SELECT * FROM silver.erp_px_cat_g1v2







