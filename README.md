# Retail Analytics Models with dbt and BigQuery

A small, tested dbt project that turns raw point-of-sale data into an orders fact table and a store performance mart on Google BigQuery.

I built this in a dbt Labs University Workshop during my MSc Business Analytics at the University of Birmingham. The data is dbt's Jaffle Shop sample, not a real business.

**8 models | 6 seeds | 33 tests | BigQuery**

## The question

How do order volume and order value vary at the store, and where is there room to grow revenue?

## What I found

**The store is busiest early, but those orders are worth about half as much.**

| Order time | Orders | Share of orders | Share of revenue | Average order | Items per order |
|---|---:|---:|---:|---:|---:|
| Before 9am | 283 | 41% | 27% | $6.79 | 1.07 |
| 9am onwards | 403 | 59% | 73% | $13.16 | 1.72 |

The early average was lower on every one of the 15 days that had orders in both periods.

The raw data suggests why: only 3.9% of orders before 9am include food, compared with 30.5% later in the day.

**Next step:** trial a breakfast drink and food bundle, and measure it against average order value before 9am. To track that in the mart, I would first add product type to the model.

<details>
<summary>Query behind the table</summary>

```sql
select
    if(extract(hour from ordered_at) < 9, 'Before 9am', '9am onwards') as order_time,
    count(*) as orders,
    round(count(*) / sum(count(*)) over (), 2) as share_of_orders,
    round(sum(order_total) / sum(sum(order_total)) over (), 2) as share_of_revenue,
    round(avg(order_total), 2) as average_order,
    round(avg(item_count), 2) as items_per_order
from `<your_project>.<your_dataset>.fct_orders`
group by 1
order by 1 desc
```

</details>

## How the data flows

```mermaid
flowchart LR
    rc[raw_customers] --> sc[stg_customers]
    ro[raw_orders] --> so[stg_orders]
    rs[raw_stores] --> ss[stg_stores]
    ri[raw_items] --> si[stg_items]
    rp[raw_products] --> sp[stg_products]
    ru[raw_supplies] --> su[stg_supplies]
    sc --> f[fct_orders]
    so --> f
    ss --> f
    si --> f
    f --> m[mart_store_performance]
```

Staging names are shortened here. The full names start with `stg_jaffle_shop__`.

| Layer | Models | What it does |
|---|---|---|
| Staging | 6 | Renames columns, sets data types and converts cents to dollars |
| `fct_orders` | 1 | One row per order, with customer, store, item count and a first-order flag |
| `mart_store_performance` | 1 | One row per store, with orders, customers, revenue and average order value |

Products and supplies are staged and tested, but no mart uses them yet.

## Data quality

The 33 tests check that keys are unique and not null, and that each order total equals its subtotal plus tax.

**The problem I learned most from:** `raw_supplies` has 65 rows but only 29 different supply IDs, so a uniqueness test on `id` fails. The data isn't wrong. The same supply is used in several products, so each row is really one supply *per product*. I fixed it with a surrogate key built from `id` and `sku`, the same pattern dbt's Jaffle Shop project uses, then tested that key for uniqueness.

## Run it yourself

You need dbt, a BigQuery project and a `university_workshop` profile in your `profiles.yml`. This project was built with dbt Fusion 2.0.0-preview.196.

```bash
dbt deps
dbt seed
dbt build
```

Run `dbt seed` first. The models read the seeded tables as sources, so dbt doesn't know it has to load them before testing.

Last full build: 15 December 2026, with all 47 steps successful (6 seeds, 8 models and 33 tests).

## Limitations

- **One store, 16 days.** There are 686 orders, all from Philadelphia in September 2016. The store mart is designed for several stores but currently returns one row.
- **Sample data.** The finding shows the method and isn't evidence about a real shop.
- **Small scale.** The models are views, so they're recalculated each time they're queried. Larger data would need tables or incremental models.
- **No scheduling.** The project runs by hand.

## Credits

The starter project, seed data and `cents_to_dollars` macro come from the dbt Labs University Workshop, which is based on [Jaffle Shop](https://github.com/dbt-labs/jaffle-shop). I wrote the source definitions, staging models, marts and tests, with the staging layer following the workshop's guided section. MIT licensed, see [LICENSE](LICENSE).
