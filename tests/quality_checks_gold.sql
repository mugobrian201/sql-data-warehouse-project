/*
===============================================================================================================
  QUALITY CHECKS
===============================================================================================================
Script Purpose : 
    This script performs quality checks to validate the integrity, consistency ans accuracy of thr Gold Layer.
    These checks ensure;
    - Uniqueness of surrogate keys in dimension tables
    - Referential integrity between fact and dimension tables
    - Validation of relationships in the data model for analytical purposes

Usage Notes ; 
    - Run these checks after data loading the silver layer
    - Investigate and resolve any discrepancies found during the checks
============================================================================================================
  */









/*
===============================================================================================================
  QUALITY CHECK FOR CUSOMER DIMENSION TABLE
===============================================================================================================
  */
-- TIP; AFTER JOINING TABLES, CHECK IF ANY DUPLICATES WERE INTRODUCED BY THE JOIN LOGIC
-- Using subquery, below
SELECT cst_id, COUNT(*) FROM
(
SELECT 
	ci.cst_id,
	ci.cst_key,
	ci.cst_firstname,
	ci.cst_last_name,
	ci.cst_marital_status,
	ci.cst_gndr,
	ci.cst_create_date,
	ca.bdate,
	ca.gen,
	la.cntry
FROM silver.crm_cust_info ci
LEFT JOIN silver.erp_cust_az12 ca
ON		  ci.cst_key = ca.cid
LEFT JOIN silver.erp_loc_a101 la
ON        ci.cst_key = la.cid
)t GROUP BY cst_id
HAVING COUNT(*) > 1


-- Additionally, there are two columns with gender (from two different tables)
-- Need to integrate these two tables
SELECT DISTINCT
	ci.cst_gndr,
	ca.gen,
	CASE WHEN ci.cst_gndr != 'n/a' THEN ci.cst_gndr -- CRM is the Master for gender info
	ELSE COALESCE(ca.gen, 'n/a')
	END AS new_gen
FROM silver.crm_cust_info ci
LEFT JOIN silver.erp_cust_az12 ca
ON		  ci.cst_key = ca.cid
LEFT JOIN silver.erp_loc_a101 la
ON        ci.cst_key = la.cid
ORDER BY 1,2
-- Shows there are instances showing different genders or one table is male/female, the other is n/a or vv
-- In such scenarios, the MASTER TABLE holds more data accuracy , and in this context, more data accuracy on customer information

/*
===============================================================================================================
  QUALITY CHECK FOR PRODUCT DIMENSION TABLE
===============================================================================================================
  */
SELECT
prd_key, 
COUNT(*)
FROM (
SELECT 
	pn.prd_id, 
	pn.cat_id,
	pn.prd_key,
	pn.prd_nm,
	pn.prd_cost, 
	pn.prd_line, 
	pn.prd_start_dt, 
	pn.prd_end_dt,
	pcg.cat,
	pcg.subcat,
	pcg.maintenance
FROM silver.crm_prd_info pn
LEFT JOIN silver.erp_px_cat_g1v2 pcg
ON pn.cat_id = pcg.id
WHERE prd_end_dt IS NULL -- If End Date is NULL then it is the current info of the Product (Filters out all historical data)
)t GROUP BY prd_key
HAVING COUNT(*) > 1


SELECT * FROM gold.dim_products



/*
===============================================================================================================
  QUALITY CHECK FOR FACT SALES TABLE
===============================================================================================================
  */
SELECT * FROM gold.fact_sales

-- Fact Check
-- Check if all dimension tables can successfully join to the fact table
SELECT * FROM gold.fact_sales f
LEFT JOIN gold.dim_customers c
ON c.customer_key = f.customer_key
WHERE c.customer_key IS NULL

SELECT * FROM gold.fact_sales f
LEFT JOIN gold.dim_products p
ON p.product_key = f.product_key
WHERE p.product_key IS NULL
SELECT DISTINCT gender  FROM gold.dim_customers
