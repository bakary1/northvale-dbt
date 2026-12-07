{# one row per order: how many items, how much, and how much of it was Tech #}
with items as (

    select * from {{ ref('stg_northvale__order_items') }}

),

categories as (

    select * from {{ ref('product_categories') }}

),

joined as (

    select
        it.order_id,
        it.quantity,
       {{ cents_to_dollars('it.quantity * it.unit_price_cents') }} as line_amount,
        cg.department
    from items it
    left join categories cg on it.category_code = cg.category_code
)

select 
    order_id,
    sum(quantity) as item_quantity,
    sum(line_amount) as items_amount,
    sum(case when department = 'Tech' then line_amount else 0 end) as tech_amount
from joined
group by order_id