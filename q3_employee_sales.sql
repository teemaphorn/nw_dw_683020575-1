-- Q3: ยอดขายและจำนวนออเดอร์ของพนักงานแต่ละคน
select
    e.employee_id,
    e.first_name || ' ' || e.last_name as employee_name,
    e.job_title,
    count(distinct f.order_id) as total_orders,
    round(sum(f.net_amount), 2) as total_revenue
from main_warehouse.fact_sales f
join main_warehouse.dim_employee e using (employee_key)
group by 1, 2, 3
order by total_revenue desc

