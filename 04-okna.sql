-- № 13. Топ товаров по городам
with sales as(
		select o.city,
               p.product_name,
              ROUND(SUM(oi.quantity * oi.item_price_usd), 2) AS revenue_usd
		from lumen.order_items as oi 
		join lumen.orders as o
		  on oi.order_id = o.order_id 
		join lumen.products as p
		  on p.product_id= oi.product_id
		where o.status='completed'
		 and o.order_ts>= date '2025-07-01'
		 and o.order_ts < date '2026-07-01'
		group by o.city, p.product_name, p.product_id
),
ranked as(
	  select city,
	         product_name,
	         revenue_usd,
	         row_number() over(partition by city 
	         					order by revenue_usd desc,product_name) as rn
      from sales   					
) 
select city,product_name,revenue_usd,rn
from ranked
where rn<=3
order by city,rn;

комментарий: топ 3 товаров по выручке в каждом городе
рекомендация: проанализировать причины популярности этих товаров и предложить меры по их увеличению.

-- № 14. Актуальные адреса
with ranked as (
    select customer_id,
           address,
           updated_at,
           row_number() over (partition by customer_id
                              order by updated_at desc nulls last, address desc) as rn
    from lumen.customer_addresses
)
select customer_id, address, updated_at
from ranked
where rn = 1
order by customer_id
limit 20;

вопрос: Найди актуальные адреса клиентов.
комментарий: актуальные адреса клиентов
рекомендация: проанализировать причины популярности этих товаров и предложить меры по их увеличению.

-- № 15. Динамика и скользящее среднее
with monthly as(
		select date_trunc('month', o.order_ts)::date as month,
		       sum(oi.quantity*oi.item_price_usd)  as  revenue_usd
		from lumen.orders as  o
		join lumen.order_items as oi
		  on o.order_id=oi.order_id
		where status='completed'
		group by 1
),
calc as(
     select month,
            revenue_usd,
            round(100.0*(revenue_usd-lag(revenue_usd) over w)
                  /nullif(lag(revenue_usd) over w,0),1)  as  mom_pct,
            round(avg(revenue_usd) over (order by month 
                  rows between 2 preceding and current row),2)  as  ma3
      from monthly
      window w as (order by month)
)
select month,
       round(revenue_usd,2)  as revenue_usd,
       mom_pct,
       ma3
from calc
where month >= date '2024-07-01'
order by month;
Вопрос: Покажи динамику выручки по месяцам, месячный рост выручки в процентах и скользящее среднее за 3 месяца.
комментарий: динамика выручки по месяцам, месячный рост выручки в процентах и скользящее среднее за 3 месяца.
рекомендация:рекомендуется учитывать сезонность продаж, заранее готовиться к периодам высокого спроса и 
принимать меры для поддержания выручки в менее активные месяцы

-- № 16. Удержание по каналам
with last_month as(
	  select date_trunc('month', max(order_ts))::date as  lm
	  from lumen.orders o 
),
first_buy as(
	  select customer_id,
	  date_trunc('month', min(order_ts))::date as cohort_month
	  from lumen.orders o 
	  where status='completed'
	  group by customer_id 
),
cohort as(
		select fb.customer_id,
		       fb.cohort_month,
		       c.first_channel
		from first_buy as fb
		join lumen.customers as c
		  on c.customer_id=fb.customer_id
		where c.first_channel in ('email','social_ads')
		    and fb.cohort_month >= date '2025-07-01'
		    and fb.cohort_month < date '2026-07-01'
),
activity as(
         select distinct customer_id,
         date_trunc('month',order_ts)::date as active_month
         from lumen.orders o where status='completed'
),
cohort_activity as(
    select c.first_channel, c.cohort_month, c.customer_id,
          (extract(year  FROM a.active_month) - extract(year  FROM c.cohort_month)) * 12
         + (extract(month FROM a.active_month) - extract(month FROM c.cohort_month)) AS m
    FROM cohort c
    join activity as a
      on a.customer_id=c.customer_id 
    where a.active_month >= c.cohort_month 
)
select ca.first_channel,
       ca.cohort_month,
       100.0 AS m0,
       case when ca.cohort_month + interval '1 month' <= lm.lm THEN
            round(100.0 * count(DISTINCT ca.customer_id) FILTER (WHERE m = 1)
                  / count(DISTINCT ca.customer_id) FILTER (WHERE m = 0), 1) END AS m1,
       case when ca.cohort_month + interval '2 month' <= lm.lm THEN
            round(100.0 * count(DISTINCT ca.customer_id) FILTER (WHERE m = 2)
                  / count(DISTINCT ca.customer_id) FILTER (WHERE m = 0), 1) END AS m2,
       case when ca.cohort_month + interval '3 month' <= lm.lm THEN
            round(100.0 * count(DISTINCT ca.customer_id) FILTER (WHERE m = 3)
                  / count(DISTINCT ca.customer_id) FILTER (WHERE m = 0), 1) END AS m3
from cohort_activity ca
cross join last_month lm
where ca.m between 0 and 3
group by ca.first_channel ,ca.cohort_month , lm.lm 
order by ca.first_channel ,ca.cohort_month;

Вопрос: Покажи динамику удержания по каналам.
комментарий: динамика удержания по каналам.
рекомендация: проанализировать причины удержания клиентов по каналам и предложить меры по их увеличению.