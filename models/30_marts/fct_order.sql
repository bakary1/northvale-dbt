{{
    config(
        materialized="incremental",
        unique_key="order_id",
        incremental_strategy="merge",
        on_schema_change="append_new_columns"
    )
}}

{% set lookback_days = 7 %}

with orders as (

    select 
        order_id,
            customer_id,
            ordered_at,
            order_date,
            order_status,
            {{ cents_to_dollars('shipping_cents') }} as shipping_amount

    from {{ ref('stg_northvale__orders') }}

    {% if is_incremental() %}
        -- re-read recent orders: their status, items and payments may still change
    where ordered_at >= {{ dbt.dateadd('day', -lookback_days, '(select max(ordered_at) from ' ~ this ~ ')') }}
    {% endif %}

),

items as (

    select
        order_id,
        item_quantity,
        items_amount,
        tech_amount

    from {{ ref('int_order_items_summarized') }}

),

payments as (

    select
        order_id,
        credit_card_amount,
        paypal_amount,
        apple_pay_amount,
        gift_card_amount,
        total_paid

    from {{ ref('int_order_payments_pivoted') }}

)

select
    o.order_id,
    o.customer_id,
    o.ordered_at,
    o.order_date,
    o.order_status,
    o.order_status = 'completed' as is_completed,
    coalesce(i.item_quantity, 0) as item_quantity,
    coalesce(i.items_amount, 0) as items_amount,
    coalesce(i.tech_amount, 0) as tech_amount,
    o.shipping_amount,
    coalesce(i.items_amount, 0) + o.shipping_amount as order_total,
    coalesce(p.credit_card_amount, 0) as credit_card_amount,
    coalesce(p.paypal_amount, 0) as paypal_amount,
    coalesce(p.apple_pay_amount, 0) as apple_pay_amount,
    coalesce(p.gift_card_amount, 0) as gift_card_amount,
    coalesce(p.total_paid, 0) as total_paid
from orders o
left join items i on o.order_id = i.order_id
left join payments p on o.order_id = p.order_id