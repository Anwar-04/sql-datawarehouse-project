/*
=================================================================================
Quality checks
==================================================================================

Script purpose:
      this script performs various quality checks for data consistency ,accuracy,
      and standardization across the 'silver' schemas . it includes checks for :
      --NULL or duplicate primary keys.
      --Unwanted spaces in string fields.
      --data standardization and consistancy.
      --Invalid date ranges and orders.
      --Data consistency between related fields.

Usage notes:
      --Run these checks after data loading  into silver layer .
      --Investigate and resolve any discriepancies found during the checks.
===================================================================================

*/


--CLEANING OF cust_info
--CHECK FOR NULLS OR DUPLICATES IN PRIMARY KEY
--EXPECTATIONS : NO RESULTS

SELECT
cst_id,
COUNT(*) AS no_of_id
FROM bronze.crm_cust_info
GROUP BY cst_id
HAVING COUNT(*)>1 OR cst_id IS NULL;

--check for unwanted spaces
--EXPECTATION : NO RESULTS
SELECT
cst_first_name,
cst_last_name
FROM bronze.crm_cust_info
WHERE cst_first_name != TRIM(cst_first_name)
OR cst_last_name != TRIM(cst_last_name);


--DATA STANDARDIZATION &CONSISTANCY
SELECT DISTINCT
cst_gndr
FROM bronze.crm_cust_info;

--QUALITY CHECK AFTER INSERTING THE CLEAN DATA INTO SILVER.crm_cust_info LAYER

SELECT
cst_first_name,
cst_last_name
FROM silver.crm_cust_info
WHERE cst_first_name != TRIM(cst_first_name)
OR cst_last_name != TRIM(cst_last_name);


--DATA STANDARDIZATION &CONSISTANCY
SELECT DISTINCT
cst_gndr
FROM silver.crm_cust_info;



--CLEANING OF prd_info
SELECT*
FROM bronze.crm_prd_info;
--CHECK FOR DUPLICATE ID
SELECT
prd_id,
COUNT(*)
FROM bronze.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*)>1 OR prd_id IS NULL;

--CHECK FOR UNWANTED SPACES
--EXPECTATION: NO RESULTS
SELECT
prd_nm
FROM bronze.crm_prd_info
WHERE TRIM(prd_nm)!=prd_nm;

--CHECK FOR NULLS OR NEGATIVE NUMBERS
--EXPECTATION: NO RESULTS
SELECT
prd_cost
FROM bronze.crm_prd_info
WHERE prd_cost  < 0  OR  prd_cost IS NULL;


--DATA STANDARDIZATION AND CONSISTANCY
--EXPECTED RESULT:NO RESULTS
SELECT 
prd_line
FROM bronze.crm_prd_info
WHERE TRIM(prd_line)!=prd_line;


--CHECK FOR INVALID DATE ORDERS
--END DATE MUST NOT BE EARLIER THAN THE START DATE
SELECT
prd_start_dt,
prd_end_dt          
FROM bronze.crm_prd_info
WHERE prd_start_dt > prd_end_dt ;


--QUALITY CHECK AFTER INSERTING THE CLEAN DATA INTO SILVER.crm_prd_info LAYER

SELECT*
FROM bronze.crm_prd_info;
--CHECK FOR DUPLICATE ID
SELECT
prd_id,
COUNT(*)
FROM silver.crm_prd_info
GROUP BY prd_id
HAVING COUNT(*)>1 OR prd_id IS NULL;

--CHECK FOR UNWANTED SPACES
--EXPECTATION: NO RESULTS
SELECT
prd_nm
FROM silver.crm_prd_info
WHERE TRIM(prd_nm)!=prd_nm;

--CHECK FOR NULLS OR NEGATIVE NUMBERS
--EXPECTATION: NO RESULTS
SELECT
prd_cost
FROM silver.crm_prd_info
WHERE prd_cost  < 0  OR  prd_cost IS NULL;


--DATA STANDARDIZATION AND CONSISTANCY
--EXPECTED RESULT:NO RESULTS
SELECT 
prd_line
FROM silver.crm_prd_info
WHERE TRIM(prd_line)!=prd_line;


--CHECK FOR INVALID DATE ORDERS
--END DATE MUST NOT BE EARLIER THAN THE START DATE
SELECT
prd_start_dt,
prd_end_dt          
FROM silver.crm_prd_info
WHERE prd_start_dt > prd_end_dt ;


--CLEAN AND LOAD bronze.crm_sales_details INTO  silver.crm_sales_details
SELECT
sls_ord_num ,
sls_prd_key , 
sls_cust_id ,
sls_order_dt ,
sls_ship_dt ,
sls_due_dt ,
sls_sales ,
sls_quantity ,
sls_price 
FROM bronze.crm_sales_details;


/*sls_ord_num, sls_prd_key, sls_cust_id are good no need of cleaning*/


--check for invalid dates
SELECT
NULLIF(sls_order_dt,0) AS sls_order_dt
FROM bronze.crm_sales_details
WHERE sls_order_dt<=0 
OR LEN(sls_order_dt)!=8
OR sls_order_dt > 20500101
OR sls_order_dt < 19000101;

--check data consistancy between sales,quantity,and price
--> sales=quantity*price
-->values must not be NULL,zero,or negative
 SELECT
 sls_sales  AS old_sales,
 sls_quantity ,
 sls_price AS old_sls_price,
 CASE WHEN sls_sales IS NULL OR sls_price <=0 OR sls_sales!=sls_quantity*ABS(sls_price) THEN sls_quantity*ABS(sls_price)
 ELSE sls_sales
 END AS sls_sales,
 CASE WHEN sls_price IS NULL OR sls_price<=0 THEN  sls_sales/NULLIF(sls_quantity,0)
 ELSE sls_price
 END AS sls_price
FROM bronze.crm_sales_details
WHERE  sls_sales != sls_quantity*sls_price
OR sls_sales IS NULL OR  sls_quantity IS NULL OR  sls_price IS NULL
OR sls_sales <=0 OR  sls_quantity <=0 OR  sls_price <=0
ORDER BY sls_sales,sls_quantity, sls_price

--CLEANED bronze.crm_sales_details LAYER
SELECT
sls_ord_num ,
sls_prd_key , 
sls_cust_id ,
CASE WHEN sls_order_dt = 0 OR LEN(sls_order_dt) !=8 THEN NULL    --CLEAN INVALID DATES
ELSE CAST(CAST(sls_order_dt AS VARCHAR) AS DATE)                  
END AS sls_order_dt,     
CASE WHEN sls_ship_dt = 0 OR LEN(sls_ship_dt) !=8 THEN NULL    --CLEAN INVALID DATES
ELSE CAST(CAST(sls_ship_dt AS VARCHAR) AS DATE)                  
END AS sls_ship_dt ,
CASE WHEN sls_due_dt = 0 OR LEN(sls_due_dt) !=8 THEN NULL    --CLEAN INVALID DATES
ELSE CAST(CAST(sls_due_dt AS VARCHAR) AS DATE)                  
END AS sls_due_dt ,
CASE WHEN sls_sales IS NULL OR sls_price <=0 OR sls_sales!=sls_quantity*ABS(sls_price) THEN sls_quantity*ABS(sls_price)
 ELSE sls_sales
 END AS sls_sales,
 sls_quantity,
 CASE WHEN sls_price IS NULL OR sls_price<=0 THEN  sls_sales/NULLIF(sls_quantity,0)
 ELSE sls_price
 END AS sls_price 
FROM bronze.crm_sales_details;

--QUALITY CHECK FOR  silver.crm_sales_details
--AFTER LOADING CLEAN DATA FROM bronze.crm_sales_details
--EXPECTATION :NO RESULTS
SELECT*
FROM silver.crm_sales_details
WHERE sls_price<=0

--CLEAN AND LOAD erp_cust_az12
SELECT
 CASE WHEN cid LIKE'NAS%'THEN SUBSTRING(cid,4,LEN(cid))
 ELSE cid 
 END AS cid,     --to match with the column cst_key column of cust_info table
  CASE WHEN  bdate>GETDATE() THEN NULL
  ELSE bdate
  END AS bdate,
 CASE WHEN UPPER(TRIM(gen)) IN ('F','FEMALE') THEN 'Female'
      WHEN UPPER(TRIM(gen)) IN ('M','MALE') THEN 'Male'
 ELSE 'n/a'
 END AS gen
FROM bronze.erp_cust_az12;

SELECT
bdate
FROM bronze.erp_cust_az12
WHERE bdate<'1924-01-01' OR bdate>GETDATE();


SELECT DISTINCT
CASE WHEN UPPER(TRIM(gen))='F' THEN 'Female'
      WHEN UPPER(TRIM(gen))='M' THEN 'Male'
 ELSE 'n/a'
 END AS gen
FROM bronze.erp_cust_az12;


--CLEAN AND LOAD bronze.erp_loc_a101
SELECT
REPLACE(cid,'-','') AS cid,
CASE WHEN UPPER(TRIM(cntry)) IN('USA', 'US') THEN 'United States'
      WHEN UPPER(TRIM(cntry)) IN('DE' ,'GERMANY') THEN 'Germany'
      WHEN (TRIM(cntry)) ='' OR cntry IS NULL THEN 'n/a'
      ELSE TRIM(cntry)
END AS cntry
FROM bronze.erp_loc_a101;


--DATA STANDARDIZATION & CONSISTANCY
SELECT
cst_key
FROM bronze.crm_cust_info;

SELECT DISTINCT
 CASE WHEN UPPER(TRIM(cntry)) IN('USA', 'US') THEN 'United States'
      WHEN UPPER(TRIM(cntry)) IN('DE' ,'GERMANY') THEN 'Germany'
      WHEN (TRIM(cntry)) ='' OR cntry IS NULL THEN 'n/a'
      ELSE TRIM(cntry)
END AS cntry
FROM bronze.erp_loc_a101;



--CLEAN AND LOAD bronze.erp_px_cat_g1v2
SELECT
id
cat,
subcat,
maintenance
FROM bronze.erp_px_cat_g1v2;

SELECT
prd_key
FROM silver.crm_prd_info;


--CHECK UNWANTED SPACE
SELECT
cat,
subcat
FROM bronze.erp_px_cat_g1v2
WHERE TRIM(cat)!= cat OR TRIM(subcat)!= subcat     


--DATA STANDARDIZATION AND CONSISTANCY
SELECT DISTINCT
maintenance
FROM bronze.erp_px_cat_g1v2 ;

--QUALITY CHECK AFTER CLEANING AND LOADING
SELECT*
FROM silver.erp_px_cat_g1v2;


------------------------------------------
EXEC bronze.load_bronze;
EXEC silver.load_silver;
