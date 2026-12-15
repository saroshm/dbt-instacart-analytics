# Instacart Analytics with dbt and Snowflake

This project turns raw Instacart order data into tested, documented tables for analysing what customers reorder, how often they order, and which customers and products are habitual.

It uses the public Instacart Market Basket Analysis dataset: about 33.8 million order lines from 3.3 million orders, 206,000 customers and 50,000 products.

## What's inside

- **Staging:** one cleaned, renamed view per source table
- **Intermediate:** order lines joined to their orders and customers
- **Marts:** two fact tables (orders, order lines) and two dimensions (products, users)
- **Metrics:** reorder rate, days between orders, cart position and habitual customer share, defined in the dbt Semantic Layer
- **Data quality:** generic, singular and custom tests, with warning and error thresholds

The repo also contains a smaller practice project built on Snowflake's TPC-H sample data.

Author: Sarosh Mustafa