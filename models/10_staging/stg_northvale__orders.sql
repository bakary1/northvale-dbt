with source as (

    select * from {{ source('northvale', 'raw_orders') }}
),

renamed as (

    select
        id as order_id,
        customer_id,
        cast(ordered_at as timestamp) as ordered_at,
        cast(ordered_at as date) as order_date,
        shipping_cents,
        lower(trim(status)) as order_status

    from source

)

select * 
from renamed
