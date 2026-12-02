select
    id as product_id,
    cast(split_part(cast(supplier_ids as varchar), ';', 1) as integer) as supplier_id,
    cast(discontinued as boolean) as discontinued,
    replace(category, 'Dairy `dl_northwind`.`products`', 'Dairy products') as category,
    * exclude (id, supplier_ids, discontinued, category)
from {{ source('raw', 'products') }}