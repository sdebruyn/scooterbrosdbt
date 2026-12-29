{% docs dimension_key_column %}
Integer key of the dimension. `-1` is the unknown member, for a fact whose reference is empty or not in the dimension.
The key can change when the dimension is rebuilt, so build a dimension together with its facts: `dbt build -s <dimension>+`.
After a failed run, some facts can still have the old keys: fix the error and run a full build before anyone uses the reports.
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
