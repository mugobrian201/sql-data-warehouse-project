/* 
=======================================================================================================
DDL Script : Create Gold Views
=======================================================================================================
Script Purpose :
    It creates views for the Gold layer in the data warehouse
    The Gold Layer represents the final dimension and fact tables (Star Schema)

    Each view performs transformations and combines data from the Silver layer
    to produce a clean, enrinched and business-ready dataset

Usage:
    These views can be queried directly for analytics and reporting
=====================================================================================================
*/
/* 
IMPORTANT NOTE WHILE JOINING TABLES ;
  	ALWAYS START WITH THE MASTER TABLE
  	WHILE JOINING IT WITH OTHER TABLES, AVOID USING THE INNER JOIN
  	IF YOU START WITH THE MASTER TABLE, EVERYTHING ELSE WILL BE LEFT JOINED
    Joining Customer Data 
*/

CREATE VIEW gold.dim_customers AS
SELECT 
	ROW_NUMBER() OVER (ORDER BY cst_id) AS customer_key, -- Surrogate Key
	ci.cst_id AS customer_id,
	ci.cst_key AS customer_number,
	ci.cst_firstname AS first_name,
	ci.cst_last_name AS last_name,
	la.cntry AS country,
	ci.cst_marital_status AS marital_status,
	CASE WHEN ci.cst_gndr != 'n/a' THEN ci.cst_gndr -- CRM is the Master for gender info
		ELSE COALESCE(ca.gen, 'n/a')
	END AS gender,
	ca.bdate birthdate,
	ci.cst_create_date AS create_date
FROM silver.crm_cust_info ci
LEFT JOIN silver.erp_cust_az12 ca
ON		  ci.cst_key = ca.cid
LEFT JOIN silver.erp_loc_a101 la
ON        ci.cst_key = la.cid
 
-- Above information are Dimension tables (showing descriptive information)
-- Important to create a new primary key for the above information
-- Will be known as Surrogate Keys - System-generated unique identifier assigned to each record in a table (good for connecting a data model)


CREATE VIEW gold.dim_products AS
SELECT 
	ROW_NUMBER() OVER(ORDER BY pn.prd_start_dt, pn.prd_key) AS product_key,
	pn.prd_id AS product_id, 
	pn.prd_key AS product_number,
	pn.prd_nm AS product_name,
	pn.cat_id AS category_id,
	pcg.cat AS category,
	pcg.subcat AS subcategory,
	pcg.maintenance,
	pn.prd_cost AS product_cost, 
	pn.prd_line AS product_line, 
	pn.prd_start_dt AS start_date
FROM silver.crm_prd_info pn
LEFT JOIN silver.erp_px_cat_g1v2 pcg
ON pn.cat_id = pcg.id
WHERE prd_end_dt IS NULL -- If End Date is NULL then it is the current info of the Product (Filters out all historical data)




-- Building a FACT table ; Use the dimension's surrogate keys instead of IDs to easily connect facts with dimensions
-- Process known as Data Lookup
CREATE VIEW gold.fact_sales AS
SELECT 
sd.sls_ord_num AS order_number,
pr.product_key,
cu.customer_key,
sd.sls_order_dt AS order_date,
sd.sls_ship_dt AS shipping_date,
sd.sls_due_dt AS due_date,
sd.sls_sales AS sales_amount,
sd.sls_quantity AS quantity,
sd.sls_price AS price
FROM silver.crm_sales_details sd
LEFT JOIN gold.dim_products pr
ON sd.sls_prd_key = pr.product_number
LEFT JOIN gold.dim_customers cu
ON sd.sls_cust_id = cu.customer_id




-- NOTE ; In a star schema, the relationship btw fact and dimensions is 1-to-many (1:N)

