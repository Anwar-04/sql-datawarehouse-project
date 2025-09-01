/*
=======================================================================
Stored procedure: Load Bronze Layer (source-> Bronze)
=======================================================================
script purpose:
    this stored procedure loads data into the 'broze' schema from external CSV files.
    it performs the following actions:
    -Truncate the bronze tables before loading data .
    -uses the 'BULK INSERT' command to load data from CSV files files to bronze tables.

parameters:
    none.
    this stored procedure does not accept any parameters or return any values.


using Example:
EXEC bronze.load_bronze;
=========================================================================
*/


CREATE OR ALTER PROCEDURE bronze.load_bronze AS
BEGIN
      DECLARE @batch_start_time DATETIME,@batch_end_time DATETIME;
      BEGIN TRY
      SET @batch_start_time=GETDATE();
      PRINT'==========================================';
      PRINT'loading  bronze layer';
      PRINT'==========================================';

      PRINT'__________________________________________';
      PRINT'Loading crm tables';
      PRINT'__________________________________________';

        --BULK LOAD DATA FROM cust_info.csv
        TRUNCATE TABLE bronze.crm_cust_info;
        PRINT'>> inserting data into bronze.crm_cust_info';
        BULK INSERT bronze.crm_cust_info
        FROM 'C:\Temp\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_crm\cust_info.csv'
        WITH(
              FIRSTROW=2,
              FIELDTERMINATOR=',',
              TABLOCK        /*just performance enhancer*/
         );

        --CHECK BULK INSERTED DATA
        /*SELECT
        COUNT(*)
        FROM  bronze.crm_cust_info*/


        --BULK INSERT DATA FROM prd_info.csv

        TRUNCATE TABLE bronze.crm_prd_info;

        PRINT'>> inserting data into bronze.crm_prd_info';
        BULK INSERT bronze.crm_prd_info
        FROM'C:\Temp\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_crm\prd_info.csv'
        WITH(
              FIRSTROW=2,
              FIELDTERMINATOR=',',
              TABLOCK
        );
        --CHECK BULK INSERTED DATA 
        /*SELECT*
        FROM bronze.crm_prd_info;*/



        --BULK INSERT DATA FROM bronze.crm_sales_details

        TRUNCATE TABLE bronze.crm_sales_details;
        PRINT'>> inserting data into bronze.crm_sales_details';
        BULK INSERT bronze.crm_sales_details
        FROM'C:\Temp\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_crm\sales_details.csv'
        WITH(
            FIRSTROW=2,
            FIELDTERMINATOR=',',
            TABLOCK
        );


         PRINT'__________________________________________';
         PRINT' Loading erp tables';
         PRINT'__________________________________________';

        --BULK INSERT DATA FROM  cust_az12.csv
        TRUNCATE TABLE bronze.erp_cust_az12;
        PRINT'>> inserting data into  bronze.erp_cust_az12';
        BULK INSERT bronze.erp_cust_az12
        FROM'C:\Temp\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_erp\cust_az12.csv'
        WITH(
            FIRSTROW=2,
            FIELDTERMINATOR=',',
            TABLOCK
        );
         --TEST BULK LOAD OF  DATA FROM FILE cust_az12.csv
        /*SELECT*
        FROM bronze.erp_cust_az12;*/


        --BULK LOAD OF DATA FROM FILE loc_a101.csv

        TRUNCATE TABLE bronze.erp_loc_a101;
        PRINT'>> inserting data into  bronze.erp_loc_a101 ';
        BULK INSERT bronze.erp_loc_a101
        FROM 'C:\Temp\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_erp\loc_a101.csv'
        WITH(
            FIRSTROW=2,
            FIELDTERMINATOR=',',
             TABLOCK
        );

        --TEST THE BULK LOAD OF DATA FROM FILE loc_a101.csv
        /*SELECT*
        FROM  bronze.erp_loc_a101 ;*/

        --BULK LOAD OF DATA FROM FILE px_cat_g1v2.csv

        TRUNCATE TABLE bronze.erp_px_cat_g1v2;
        PRINT'>> inserting data into bronze.erp_px_cat_g1v2 ';
        BULK INSERT bronze.erp_px_cat_g1v2
        FROM 'C:\Temp\sql-data-warehouse-project\sql-data-warehouse-project\datasets\source_erp\px_cat_g1v2.csv'     -- dont forget to mention the (.csv) at the end else it gives error
        WITH(
             FIRSTROW=2,
             FIELDTERMINATOR=',',
             TABLOCK
        );

        --TEST THE BULK LOAD OF DATA FROM FILE  px_cat_g1v2.csv
        /*SELECT*
        FROM bronze.erp_px_cat_g1v2;*/

        SET @batch_end_time=GETDATE();
        PRINT'==========================';
        PRINT'Total load duration:'+ CAST(DATEDIFF(SECOND,@batch_start_time,@batch_end_time) AS NVARCHAR)+ 'seconds';
        PRINT'==========================';
    END TRY
    BEGIN CATCH
     PRINT'===========================================';
     PRINT' ERROR OCCURED DURING LOADING BRONZE LAYER ';
     PRINT'Error message'+ ERROR_MESSAGE();
     PRINT'Error message'+ CAST(ERROR_NUMBER() AS NVARCHAR);
     PRINT'===========================================';
    END CATCH

 END    --/*END OF STORED PROCEDURE*/

 --CHECK THE WE HAVE COMPLETELY LOADED bronze layer
 EXEC bronze.load_bronze
