select
    id as product_id,
    product_code,
    product_name,
    description,
    supplier_ids,                      -- ต้นทางเก็บได้หลายรหัสในชื่อเดียว เช่น 2;6
    -- เกณฑ์: ใช้ผู้จำหน่ายรายแรกเป็นผู้จำหน่ายหลัก 
    cast(split_part(supplier_ids, ';', 1) as integer) as supplier_id,
    standard_cost,
    list_price,                        -- ราคาตั้งปัจจุบัน (คนละความหมายกับ unit_price)
    reorder_level,
    target_level,
    quantity_per_unit,
    cast(discontinued as boolean) as discontinued,
    minimum_reorder_quantity,
    -- เกณฑ์ซ: คำหมวดสินค้าที่เพี้ยนในไฟล์ต้นทาง แก้กลับเป็น Dairy Products
    replace(category, '`dl_northwind`.`products`', 'products') as category,
    attachments
from {{ source('raw', 'products') }}