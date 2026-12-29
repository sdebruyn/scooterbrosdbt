# Scooter Bros

Data model of Scooter Bros, a fictional company whose riders come by scooter to deliver a customer's vehicle. It answers one question first: which orders make money, and which cost decides that?

## Layers

| Layer | Contents |
| --- | --- |
| bronze | Source tables in the Lakehouse `lh_bronze`, unchanged. |
| silver | Cleaned source tables, business rules, and the key of every dimension member (`slv_`). |
| gold | Dimensions (`dim_`) and facts (`fct_`) for reporting. |

## Facts

| Fact | One row per | Dimensions besides date |
| --- | --- | --- |
| `fct_order` | order | customer, vehicle, rider, scooter, location |
| `fct_order_line` | service within an order | customer, vehicle, service, location |
| `fct_ride` | ride | rider, scooter, location |
| `fct_impound_retrieval` | impound invoice | customer, vehicle, location |
| `fct_vehicle_repair` | work order on a customer vehicle | customer, vehicle, location, repair shop |
| `fct_scooter_maintenance` | work order on a scooter | scooter, repair shop |

Start at `fct_order`. Its contribution margin is the revenue minus the rider, scooter, vehicle, and impound cost, without overhead:

- **Revenue** is the charged amount plus the accrued Premium revenue. An order on a free Premium turn gets the part of the Premium payment that was earned since the previous turn. What is earned after the last turn of a customer is not recognized.
- **Rider cost** is the fee of every ride.
- **Scooter cost** is a flat rate per kilometer. It includes maintenance, so the invoices in `fct_scooter_maintenance` are not in the margin.
- **Vehicle cost** is the repair invoices plus the fuel of the customer vehicle.
- **Impound cost** is the fine plus the storage fee.

A cancelled order has no revenue and no costs. A failed order only has costs.

## Dimensions

- `dim_customer` has a version before and a version from the purchase of Premium. A fact refers to the version at the time of the order.
- Key `-1` means unknown or empty: the fact refers to nothing, or to something that the dimension does not have.
