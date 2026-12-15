-- Load Instacart CSVs into RAW.INSTACART: file format, stage, raw tables, COPY INTO, row-count check
use role SYSADMIN;
use warehouse LOADING_WH;

create file format if not exists RAW.INSTACART.CSV_FORMAT type = csv 
    SKIP_HEADER = 1
    EMPTY_FIELD_AS_NULL = TRUE 
    FIELD_OPTIONALLY_ENCLOSED_BY = '"' 
    comment = 'CSV format for Instacart raw files: header row, quoted fields, empty = NULL';

show file formats in schema raw.instacart;

create stage if not exists RAW.INSTACART.INSTACART_STAGE
    file_format = (format_name = 'RAW.INSTACART.CSV_FORMAT')
    comment = 'Internal stage for raw Instacart CSV uploads';

show stages in schema raw.instacart;
list @raw.instacart.instacart_stage;

-- Files uploaded to the stage via Snowsight (Add Data → Load files into a stage);
-- order_products__prior gzipped first to fit the 250 MB limit;

create table if not exists RAW.INSTACART.aisles (
    aisle_id INTEGER,
    aisle VARCHAR
    );
    
create table if not exists RAW.INSTACART.departments (
    department_id INTEGER,
    department VARCHAR
    );
    
create table if not exists RAW.INSTACART.products (
    product_id INTEGER,
    product_name VARCHAR,
    aisle_id INTEGER,
    department_id INTEGER
    );
    
create table if not exists RAW.INSTACART.orders (
    order_id INTEGER,
    user_id INTEGER,
    eval_set VARCHAR,
    order_number INTEGER,
    order_dow INTEGER,
    order_hour_of_day INTEGER,
    days_since_prior_order NUMBER(3, 1)
    );
    
create table if not exists RAW.INSTACART.order_products__prior (
    order_id INTEGER,	
    product_id INTEGER,
    add_to_cart_order INTEGER,
    reordered INTEGER
    );
    
create table if not exists RAW.INSTACART.order_products__train (
    order_id INTEGER,	
    product_id INTEGER,
    add_to_cart_order INTEGER,
    reordered INTEGER
    );

show tables in schema raw.instacart;
desc table raw.instacart.products;

copy into raw.instacart.products from @raw.instacart.instacart_stage files = ('products.csv');
copy into raw.instacart.aisles from @raw.instacart.instacart_stage files = ('aisles.csv');
copy into raw.instacart.orders from @raw.instacart.instacart_stage files = ('orders.csv');
copy into raw.instacart.departments from @raw.instacart.instacart_stage files = ('departments.csv');
copy into raw.instacart.order_products__train from @raw.instacart.instacart_stage files = ('order_products__train.csv');
copy into raw.instacart.order_products__prior from @raw.instacart.instacart_stage files = ('order_products__prior.csv.gz');

select 'products' as table_name, count(*) as row_count from raw.instacart.products
union all
select 'aisles', count(*) from raw.instacart.aisles
union all
select 'departments', count(*) from raw.instacart.departments
union all
select 'orders', count(*) from raw.instacart.orders
union all
select 'order_products__prior', count(*) from raw.instacart.order_products__prior
union all
select 'order_products__train', count(*) from raw.instacart.order_products__train
order by table_name;