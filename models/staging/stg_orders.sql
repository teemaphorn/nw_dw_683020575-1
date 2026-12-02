select
    'current'                                                                       as source_system,
    id                                                                              as order_id,
    customer_id,
    employee_id,
    shipper_id,
    cast(try_strptime(cast(order_date as varchar), '%m/%d/%Y %H:%M:%S') as date)    as order_date,
    cast(try_strptime(cast(shipped_date as varchar), '%m/%d/%Y %H:%M:%S') as date)  as shipped_date,
    cast(try_strptime(cast(paid_date as varchar), '%m/%d/%Y %H:%M:%S') as date)     as paid_date,
    payment_type,
    cast(shipping_fee as double)                                                    as shipping_fee,
    status_id                                                                       as order_status_id
from {{ source('raw', 'orders') }}