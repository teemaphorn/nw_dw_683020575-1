select
    'current' as source_system,
    id as order_id,
    status_id as order_status_id,
    cast(try_strptime(cast(order_date as varchar), '%m/%d/%Y') as date) as order_date,
    cast(try_strptime(cast(shipped_date as varchar), '%m/%d/%Y') as date) as shipped_date,
    cast(try_strptime(cast(paid_date as varchar), '%m/%d/%Y') as date) as paid_date,
    * exclude (id, status_id, order_date, shipped_date, paid_date)
from {{ source('raw', 'orders') }}