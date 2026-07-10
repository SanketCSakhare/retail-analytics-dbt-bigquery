with

fct_orders as (

    select * from {{ ref('fct_orders') }}

),

final as (

    select
        store_id,
        store_name,
        count(distinct order_id) as total_orders,
        count(distinct customer_id) as unique_customers,
        sum(order_total) as total_revenue,
        round(avg(order_total), 2) as avg_order_value,
        round(sum(item_count) / count(distinct order_id), 2) as avg_items_per_order,
        countif(is_customers_first_order) as first_time_customer_orders,
        min(order_date) as first_order_date,
        max(order_date) as most_recent_order_date

    from fct_orders
    group by 1, 2

)

select * from final
order by total_revenue desc
