{% docs dimension_key_column %}
Integer key of the dimension. `-1` is the unknown member, for a fact whose reference is empty or not in the dimension.
{% enddocs %}

{% docs durable_key_column %}
Integer that is assigned once to the natural key and never changes.
{% enddocs %}

{% docs premium_accrual %}
Revenue of the free Premium turns, one row per order that was one.

A Premium customer pays once and gets free turns without an end date. The payment is earned evenly per day over `premium_term_days` days.
A turn recognizes what was earned since the previous turn, or since the purchase of Premium, so a free turn has a fair result and no dollar
counts twice. A second turn on the same day adds 0, and nothing is earned after the term. What is earned after the last turn of a customer is
not recognized, because no order can carry it.
{% enddocs %}

{% docs customer_version %}
Customer history, one row per customer and Premium status.

The day on which a customer bought Premium splits the history in a period without and a period with Premium. The payment supplies that date,
so a dbt snapshot is not needed and the status is also right for orders from before the first load.
{% enddocs %}

{% docs scooter_maintenance %}
Outsourced maintenance and repairs of scooters, one row per work order.

Orders carry this cost through the flat rate per kilometer, so these invoices are not in the margin of an order.
There is no location: `dim_repair_shop` has the zone of the shop and `dim_scooter` the depot of the scooter.
{% enddocs %}
