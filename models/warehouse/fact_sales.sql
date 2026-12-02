with all_sales as (
    select
        'current' as source_system,
        od.order_id,
        od.product_id,
        o.customer_id,
        o.employee_id,
        coalesce(o.shipper_id, 0) as shipper_id,
        o.order_date,
        od.quantity,
        od.unit_price,
        od.discount,
        od.quantity * od.unit_price * (1 - od.discount) as net_amount
    from {{ ref('stg_order_details') }} od
    inner join {{ ref('stg_orders') }} o
        on od.order_id = o.order_id

    union all

    select
        'legacy' as source_system,
        lod.order_id,
        lod.product_id,
        lo.customer_id,
        lo.employee_id,
        coalesce(lo.shipper_id, 0) as shipper_id,
        lo.order_date,
        lod.quantity,
        lod.unit_price,
        lod.discount,
        lod.quantity * lod.unit_price * (1 - lod.discount) as net_amount
    from {{ ref('stg_legacy_order_details') }} lod
    inner join {{ ref('stg_legacy_orders') }} lo
        on lod.order_id = lo.order_id
)
select
    s.source_system,
    s.order_id,
    c.customer_key,
    e.employee_key,
    p.product_key,
    sh.shipper_key,
    d.date_key as order_date_key,
    s.quantity,
    s.unit_price,
    s.discount,
    s.net_amount,
    current_timestamp as insertion_timestamp
from all_sales s
left join {{ ref('dim_customer') }} c on s.customer_id = c.customer_id
left join {{ ref('dim_employee') }} e on s.employee_id = e.employee_id
left join {{ ref('dim_product') }} p on s.product_id = p.product_id
left join {{ ref('dim_shipper') }} sh on s.shipper_id = sh.shipper_id
left join {{ ref('dim_date') }} d on cast(strftime(s.order_date, '%Y%m%d') as integer) = d.date_key