{{
    config(
        materialized="table"
    )
}}


with customers as (

    select * from {{ ref('stg_northvale__customers') }}

),

provinces as (

    select * from {{ ref('provinces') }}

)

select
    cu.customer_id,
    cu.first_name,
    cu.last_name,
    cu.email,
    cu.signup_date,
    cu.province_code,
    pr.province_name,
    pr.region
from customers cu
left join provinces pr on cu.province_code = pr.province_code
