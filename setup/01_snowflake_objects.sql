-- Snowflake setup for the Instacart raw layer: loading warehouse, RAW db/schema, dbt read grants

use role SYSADMIN;

create warehouse if not exists LOADING_WH 
  warehouse_size = xsmall         -- xsmall, small, medium, large, ...
  auto_suspend = 60         -- idle seconds before it suspends
  auto_resume = true     -- start automatically when a query arrives
  initially_suspended = true ;  -- create it already suspended

show warehouses like 'LOADING%';

create database if not exists RAW 
    comment = 'database to load raw instacart files/tables' ;
create schema if not exists RAW.INSTACART 
    comment = 'schema inside Raw where we would load raw tables'; 

show schemas in database raw;
    
grant usage on database RAW to role PC_DBT_ROLE;
grant usage on schema RAW.INSTACART to role PC_DBT_ROLE;
grant select on all tables in schema RAW.INSTACART to role PC_DBT_ROLE;
grant select on future tables in schema RAW.INSTACART to role PC_DBT_ROLE;

show grants to role pc_dbt_role; 
show future grants in schema raw.instacart;


