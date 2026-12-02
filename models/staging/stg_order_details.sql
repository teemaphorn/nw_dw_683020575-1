select
    'current'                                                                           as source_system,
    id                                                                                  as order_detail_id,
    order_id,
    product_id,
    quantity,
    unit_price,
    cast(discount as double)                                                            as discount,
    status_id,
    cast(try_strptime(cast(date_allocated as varchar), '%m/%d/%Y %H:%M:%S') as date)    as date_allocated,
    purchase_order_id,
    inventory_id
from {{ source('raw', 'order_details') }}