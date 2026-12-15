{% docs customer_id %}
customer_id is the unique key identifying each customer.
{% enddocs %}

{% docs order_status %}
Order status, derived from the statuses of the order's line items:
- **O**: every line item is open
- **F**: every line item is fulfilled
- **P**: partially fulfilled (a mix of O and F lines)
{% enddocs %}