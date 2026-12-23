# Spec: 
agg_department_reorders

## Business question: 
Which departments drive repeat purchases, and how much volume sits behind each one?

## Grain and key: 
One row per department , department_id
Group by department_id and department_name.

## Sources: 
- ref('int_order_products_users'): one row per product in an order. Provides all the line columns.
- ref('dim_products'): one row per product. Includes department details
Join: int_order_products_users left join dim_products on product_id.

## Columns: 
dim_products.department_name, 
dim_products.department_id,
count(*) as dept_line_count , 
(sum(int_order_products_users.reordered) ÷ count(*)) as dept_reorder_rate , 

## Edge cases:
- An order line with no matching product should never happen. The not_null test on department_id catches it.
- Products with fewer than 100 lines count in the department totals.
- A department with no order lines does not appear in the output.

## Style rules:
Make 2 CTE for sources. Make 1 CTE for join. In the end run select * from final. Make final CTE for aggregation and new columns.


