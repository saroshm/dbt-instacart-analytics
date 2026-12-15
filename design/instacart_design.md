## KPIs

### Product reorder rate, read with volume
- Business question: Which products are habitual buys and which are one-off purchases; used by the category team to decide which products to keep and which to delist.
- Definition: Order lines where reordered = 1 ÷ all order lines, per product, using prior + train; volume = all order lines. Only products with ≥ 100 order lines (~10% of products, ~70% of volume); products below 100 lines get a null rate and are left out of the KPI.
- Source columns: raw.instacart.order_products__prior.product_id, raw.instacart.order_products__prior.reordered, raw.instacart.order_products__train.product_id, raw.instacart.order_products__train.reordered

### Days between orders (purchase cycle)
- Business question: How long customers typically wait before ordering again; used by marketing to time reminders and win-back campaigns, and by operations to plan inventory.
- Definition: Median of days_since_prior_order, using prior + train orders, excluding first orders (null gap) and same-day orders (0 days: likely add-on orders to the same shop, not a new purchase cycle). Reported together with % of orders where days_since_prior_order = 30 (gap of 30+ days).
- Caveats: Capped at 30 days (~13% of orders at 30), so the median is used instead of the average. Customers with 4–100 orders only.
- Source columns: raw.instacart.orders.days_since_prior_order, raw.instacart.orders.order_number, raw.instacart.orders.eval_set

### Add-to-cart position by product
- Business question: Which products are staples (added first, without browsing) and which are added later; used by the app team to decide product placement.
- Definition: Per order line, (add_to_cart_order − 1) ÷ (basket size − 1), so first = 0 and last = 1; averaged per product. Basket size = number of products in the order. Single-item orders excluded (position undefined). Only products with ≥ 100 scored lines; below that the position is null.
- Caveats: Reflects current behaviour only; products may be added first because the app already shows them first, so it can't show the effect of moving a product.
- Source columns: raw.instacart.order_products__prior.order_id, raw.instacart.order_products__prior.product_id, raw.instacart.order_products__prior.add_to_cart_order, raw.instacart.order_products__train.order_id, raw.instacart.order_products__train.product_id, raw.instacart.order_products__train.add_to_cart_order

### Share of customers in the habitual segment
- Business question: Is our base of habitual, loyal customers growing? Used by marketing and loyalty teams to track loyalty over time; the goal is to increase it.
- Definition: Per customer, reorder rate = reordered lines ÷ all lines, using prior + train and excluding each customer's first order (its lines are always reordered = 0). Only customers with ≥ 30 scored lines. Habitual = reorder rate ≥ 70%, i.e. at least 7 in 10 items bought are repeat purchases. KPI = habitual customers ÷ all qualifying customers (~19% before the minimum-lines rule; to be confirmed).
- Caveats: The 70% threshold is a judgment call; the distribution is a single hump with no natural break. Users were sampled with 4–100 orders each, so loyalty looks higher than across Instacart's full customer base.
- Source columns: raw.instacart.order_products__prior.order_id, raw.instacart.order_products__prior.reordered, raw.instacart.order_products__train.order_id, raw.instacart.order_products__train.reordered, raw.instacart.orders.order_id, raw.instacart.orders.user_id, raw.instacart.orders.order_number

## Segments
- Customers by reorder rate: habitual (reorder rate ≥ 70%) vs exploratory (< 70%); customers with < 30 scored lines are unsegmented. Stored as dim_users.is_habitual.
- Customers by order frequency: based on each customer's median days_since_prior_order (excluding first and same-day orders); bucket thresholds TBD. Stored as dim_users.order_frequency_segment.
- Customers by day of week: each customer's most frequent order_dow (ties broken by the lowest order_dow). Stored as dim_users.preferred_order_dow.

## Data caveats
- Users sampled with 4–100 orders each; no customers with 1–3 orders
- No prices or revenue
- No calendar dates; only day of week, hour, and days since prior order
- days_since_prior_order capped at 30 (30 = 30 or more)
- Timezone of order_hour_of_day not stated

## Grain

### aisles
- Grain: one row per aisle
- Key: aisle_id
- Key check: no duplicates found
- Used by KPIs: none

### departments
- Grain: one row per department
- Key: department_id
- Key check: no duplicates found
- Used by KPIs: none

### products
- Grain: one row per product
- Key: product_id
- Key check: no duplicates found
- Used by KPIs: none (KPIs use product_id from order_products; products adds names, aisles and departments for reporting)

### orders
- Grain: one row per order
- Key: order_id
- Key check: no duplicates found
- Used by KPIs: Days between orders (days_since_prior_order, order_number); Share of habitual customers (user_id, order_number)

### order_products__prior
- Grain: one row per product per order
- Key: composite (order_id, product_id)
- Key check: no duplicates found
- Used by KPIs: Product reorder rate; Add-to-cart position; Share of habitual customers

### order_products__train
- Grain: one row per product per order
- Key: composite (order_id, product_id)
- Key check: no duplicates found
- Used by KPIs: Product reorder rate; Add-to-cart position; Share of habitual customers

### order_products prior + train combined
- Grain: one row per product per order
- Key: composite (order_id, product_id)
- Key check: no order_id appears in both tables: [to confirm]

### KPI reporting grain
- Product reorder rate: per product
- Days between orders: one number overall (median across qualifying orders)
- Add-to-cart position: per product
- Share of habitual customers: one number overall (the habitual label is calculated per customer; the KPI is the share across customers)

## Models

### Staging (one model per raw table: rename and cast only)
#### stg_instacart__aisles
- Grain: one row per aisle
- Built from: raw.instacart.aisles
- Feeds KPIs: none

#### stg_instacart__departments
- Grain: one row per department
- Built from: raw.instacart.departments
- Feeds KPIs: none

#### stg_instacart__products
- Grain: one row per product
- Built from: raw.instacart.products
- Feeds KPIs: none (KPIs use product_id from order_products; products adds names, aisles and departments for reporting)

#### stg_instacart__orders
- Grain: one row per order
- Built from: raw.instacart.orders
- Feeds KPIs: Days between orders (days_since_prior_order, order_number); Share of habitual customers (user_id, order_number)

#### stg_instacart__order_products__prior
- Grain: one row per order per product
- Built from: raw.instacart.order_products__prior
- Feeds KPIs: Product reorder rate; Add-to-cart position; Share of habitual customers

#### stg_instacart__order_products__train
- Grain: one row per order per product
- Built from: raw.instacart.order_products__train
- Feeds KPIs: Product reorder rate; Add-to-cart position; Share of habitual customers

### Intermediate
#### int_order_products_users
- Grain: one row per order per product
- Built from: stg_instacart__order_products__prior, stg_instacart__order_products__train, stg_instacart__orders
- Feeds KPIs: Product reorder rate; Add-to-cart position; Share of habitual customers
- Notes: Union all of prior and train, then left join to stg_instacart__orders on order_id to add user_id, order_number and eval_set. Adds is_first_order (order_number = 1) and basket_size (max add_to_cart_order partitioned by order_id).

### Facts
#### fct_orders
- Grain: one row per order
- Primary key: order_id (unique, not null)
- Foreign keys: user_id (joins to dim_users)
- Built from: stg_instacart__orders
- Measures: days_since_prior_order
- Other columns: order_number, order_dow, order_hour_of_day, eval_set
- Feeds KPIs: Days between orders (purchase cycle)
- Feeds segments: Customers by order frequency, customers by day of week
- Notes: Filtered on eval_set in ('prior', 'train'). Test orders are excluded because they have no product lines, so this fact covers the same orders as the order-lines data. days_since_prior_order is capped at 30 days (30 = 30 or more). Keeps first orders (null) and same-day orders (0). The KPI filters them out, not the fact, so other uses of the table still have every order.

#### fct_order_products
- Grain: one row per order per product
- Primary key: composite (order_id, product_id); the pair is unique, each column not null
- Foreign keys: order_id (joins to fct_orders), product_id (joins to dim_products), user_id (joins to dim_users)
- Built from: int_order_products_users
- Measures: reordered, add_to_cart_order
- Other columns: basket_size, is_first_order, order_number, eval_set
- Feeds KPIs: Product reorder rate; Add-to-cart position; Share of habitual customers
- Feeds segments: Customers by reorder rate (habitual vs exploratory)
- Notes: Covers prior + train only (test orders have no product lines). Keeps first-order lines and single-item orders. The KPIs filter them out, not the fact: Share of habitual customers excludes first-order lines, and Add-to-cart position excludes single-item orders (basket_size = 1). reordered is always 0 on first-order lines.

### Dimensions
#### dim_products
- Grain: one row per product
- Primary key: product_id (unique, not null)
- Built from: int_order_products_users, stg_instacart__products, stg_instacart__aisles, stg_instacart__departments
- Descriptive attributes: product_name, aisle_name, department_name
- Derived attributes:
  - reorder_rate: reordered lines ÷ all lines; only for products with ≥ 100 lines, otherwise null
  - order_line_count: total lines
  - avg_add_to_cart_position: average of (add_to_cart_order − 1) ÷ (basket_size − 1), excluding single-item orders; only for products with ≥ 100 scored lines, otherwise null
  - segment: habitual vs one-off (threshold TBD); null when reorder_rate is null
- Notes: Left join from stg_instacart__products to the other tables, so a product with no orders shows 0 in order_line_count and null in reorder_rate, avg_add_to_cart_position and segment. Derived attributes are recalculated on every dbt run.
- Used by: Product reorder rate KPI (reads reorder_rate and order_line_count; filters to ≥ 100 lines; groups by aisle/department for category teams), Add-to-cart position KPI (reads avg_add_to_cart_position for the app team), product segments (habitual vs one-off, filters on the segment column)

#### dim_users
- Grain: one row per customer
- Primary key: user_id (unique, not null)
- Built from: int_order_products_users, stg_instacart__orders
- Descriptive attributes: none in the source (Instacart provides no customer details)
- Derived attributes:
  - order_count: number of prior + train orders
  - scored_line_count: lines excluding the customer's first order
  - reorder_rate: reordered lines ÷ scored lines; only for customers with ≥ 30 scored lines, otherwise null
  - is_habitual: true when reorder_rate ≥ 0.70, false when below; null when reorder_rate is null. Checked: 20.5% of customers with a rate are habitual (33,961 of 165,448); 40,761 customers have no rate (< 30 scored lines)
  - median_days_between_orders: median days_since_prior_order, excluding first and same-day orders
  - order_frequency_segment: buckets of median_days_between_orders: 1_weekly (≤ 7), 2_fortnightly (8–14), 3_every_3_weeks (15–21), 4_monthly (22–29), 5_infrequent (30, the cap); null when median_days_between_orders is null
  - preferred_order_dow: most frequent order_dow (ties broken by the lowest order_dow)
- Notes: Covers prior + train only. Every user has at least 4 orders (dataset sampling), so order_count is never null. median_days_between_orders and order_frequency_segment are null for 14 customers whose repeat orders were all same-day. days_since_prior_order is capped at 30, so 5_infrequent means 30 or more days and includes customers who reliably order every 30 days. Derived attributes are recalculated on every dbt run.
- Notes : preferred_order_dow ties go to the lowest order_dow, which inflates day 0; Instacart doesn't document the day mapping (0 = Sunday is assumed).
- Used by: Share of habitual customers KPI (habitual customers ÷ customers with non-null is_habitual), customer segments (by reorder rate, order frequency and day of week)
