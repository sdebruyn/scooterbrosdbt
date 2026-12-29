{% docs __overview__ %}
# Scooter Bros

This dbt project builds the data warehouse of Scooter Bros, a fictional company that delivers customer vehicles by scooter rider.
It answers one question first: which orders make money, and which cost group decides that?

Start at `fct_order`: one row per order with the revenue, every cost group, the contribution margin, and whether the order was profitable.

## Layers

| Layer | Schema | Lineage color | Contents |
| --- | --- | --- | --- |
| bronze | `lh_bronze.dbo` | bronze | Shortcuts with a CSV transform, one table per file. |
| silver | `silver` | silver | Views. One per bronze table with explicit types, readable names, and empty strings as null, and views with business rules on top of those. |
| silver, durable keys | `silver` | silver | Tables that only append. A rebuild would change every key. |
| gold | `gold` | gold | Dimensions (`dim_`) and facts (`fct_`). |

Sources are green in docs that you generate locally, because dbt cannot set their color. Only the published docs show them in bronze.

## Facts

| Fact | One row per | Dimensions besides date |
| --- | --- | --- |
| `fct_order` | order | customer, vehicle, rider, scooter, location |
| `fct_order_line` | service within an order | customer, vehicle, service, location |
| `fct_ride` | ride | rider, scooter, location |
| `fct_impound_retrieval` | impound invoice | customer, vehicle, location |
| `fct_vehicle_repair` | work order on a customer vehicle | customer, vehicle, location, repair shop |
| `fct_scooter_maintenance` | work order on a scooter | scooter, repair shop |

## Contribution margin

Revenue minus rider, scooter, vehicle, and impound cost. Overhead is not included.

- **Revenue** is the charged amount plus the accrued Premium revenue. A free Premium turn gets the part of the Premium payment that was earned since the previous turn.
  What is earned after the last turn of a customer is not recognized, because no order can carry it.
- **Rider cost** is the fee of every ride.
- **Scooter cost** is a flat rate per kilometer that covers depreciation, charging, maintenance, and theft.
- **Vehicle cost** is the repair invoices plus the fuel of the customer vehicle.
- **Impound cost** is the fine plus the storage fee.

## Keys

- Every dimension has an integer key from a durable key map (`slv_keys__<entity>`), so keys do not change between runs.
- `dim_customer` keeps the Premium history: `customer_key` per version, `customer_durable_key` per customer.
- Member `-1` means unknown or empty: the fact refers to nothing, or to something that the dimension does not have.
- Date keys are `yyyymmdd` integers.
{% enddocs %}
