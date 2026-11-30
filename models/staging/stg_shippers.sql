select
    id as shipper_id,
    company as shipper_company,
    * exclude (id, company)
from {{ source('raw', 'shippers') }}