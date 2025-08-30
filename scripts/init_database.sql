/* 
===========================
create Database and schemas
============================
script purpose:
this script creates a new database named 'Database',
the script setsup three schemas within the database:'bronze','silver',and 'gold'.
*/
-- create the 'Datawarehouse' Database
CREATE DATABASE DataWarehouse;
GO

USE DataWarehouse;
GO

--create schemas
CREATE SCHEMA bronze;
GO                      --GO : separate batches when working with multiple SQL statements
CREATE SCHEMA silver;
GO
CREATE SCHEMA gold;
GO
