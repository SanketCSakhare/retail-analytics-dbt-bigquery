with

orders as (

    select * from {{ ref('stg_jaffle_shop__orders') }}

),

customers as (

    select * from {{ ref('stg_jaffle_shop__customers') }}

),

stores as (

    select * from {{ ref('stg_jaffle_shop__stores') }}

),

items as (

    select * from {{ ref('stg_jaffle_shop__items') }}

),

order_item_counts as (

    select
        order_id,
        count(*) as item_count

    from items
    group by 1

),

customer_order_sequence as (

    select
        order_id,
        customer_id,
        row_number() over (partition by customer_id order by ordered_at) as customer_order_number

    from orders

),

final as (

    select
        orders.order_id,
        orders.customer_id,
        customers.customer_name,
        orders.store_id,
        stores.store_name,
        orders.order_date,
        orders.ordered_at,
        orders.order_subtotal,
        orders.order_tax_paid,
        orders.order_total,
        coalesce(order_item_counts.item_count, 0) as item_count,
        customer_order_sequence.customer_order_number = 1 as is_customers_first_order

    from orders
    left join customers on orders.customer_id = customers.customer_id
    left join stores on orders.store_id = stores.store_id
    left join order_item_counts on orders.order_id = order_item_counts.order_id
    left join customer_order_sequence on orders.order_id = customer_order_sequence.order_id

)

select * from final
