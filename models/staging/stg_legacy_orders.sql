select
    'legacy'                        as source_system,
    id                              as order_id,
    customer_id,
    employee_id,
    shipper_id,
    cast(order_date as date)        as order_date,
    cast(shipped_date as date)      as shipped_date,
    cast(null as date)              as paid_date,
    null                            as payment_type,
    shipping_fee,
    null                            as order_status_id
from {{ source('raw', 'legacy_orders') }}