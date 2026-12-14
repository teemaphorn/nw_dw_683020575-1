-- Q1: ยอดขายของแต่ละหมวดสินค้า รายปี
select
    p.category,
    d.year,
    round(sum(f.net_amount), 2) as revenue