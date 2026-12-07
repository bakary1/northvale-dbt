{# one row per order, one column per payment method (successful payments only) #}
{% set payment_methods = ["credit_card", "paypal", "apple_pay", "gift_card"] %}

with payments as (

    select * from {{ ref('stg_northvale__payments') }}
    where payment_status = 'success'

),

pivoted as (

    select 
        order_id,
        {{ dbt_utils.pivot('payment_method', payment_methods, agg='sum', then_value='amount', suffix='_amount') }},
        sum(amount) as total_paid
    from payments
    group by order_id
)

select * 
from pivoted