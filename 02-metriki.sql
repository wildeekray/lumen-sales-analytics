-- № 4. Метрики по каналам
select
    c.first_channel,
    COUNT(DISTINCT o.order_id) AS orders_cnt,
    COUNT(DISTINCT o.customer_id) AS customers_cnt,
    ROUND(SUM(oi.quantity * oi.item_price_usd), 2) AS revenue_usd,
    ROUND(AVG(p.unit_price_usd), 2) AS avg_price_usd
from lumen.orders o
join lumen.customers c
    on o.customer_id = c.customer_id
join lumen.order_items as oi 
    on o.order_id = oi.order_id
join lumen.products as p
    on oi.product_id= p.product_id 
where o.order_ts >= CURRENT_DATE - INTERVAL '1 year'
GROUP BY c.first_channel
ORDER BY revenue_usd desc;

--Вопрос: За последний год сгруппируй заказы по first_channel. Выведи количество 
--заказов (orders_cnt), покупателей (customers_cnt), выручку в USD (revenue_usd) 
--и средний чек по сумме заказа (avg_price_usd). Отсортируй по выручке.

[sql/02-metriki.sql](sql/training<4>m2analyse.sql)

--Результаты запроса:
[organic	5802	3503	298028.32	31.81]
email	2346	1001	133383.40	33.96
social_ads	2051	1365	111540.77	33.73
referral	1696	925	98159.68	33.95
search_ads	1186	975	48720.46	26.65]

--комментарий: по organic самый большой средний чек, но и самый большой объем продаж.
--email и social_ads имеют меньший средний чек, но и меньший объем продаж.
--referral и search_ads имеют самый маленький средний чек и самый маленький объем продаж.

-- № 5. Статусы по каналам
SELECT c.category_name,
       round(100.0 * count(distinct o.order_id) filter(where o.status='returned')/count(distinct o.order_id),1) as returned_cnt,
       round(100.0 * count(distinct o.order_id) filter(where o.status='cancelled')/count(distinct o.order_id),1) as cancelled_pct
FROM lumen.order_items as oi
join lumen.orders  AS o   
    on o.order_id = oi.order_id
join lumen.products as p
    on oi.product_id = p.product_id
join lumen.categories as c
    on p.category_id= c.category_id
where o.status IN ('returned', 'cancelled')
group by c.category_name, c.category_id
order by returned_cnt desc, c.category_name;

--Вопрос:Какова доля заказов со статусами cancelled и returned в каждом 
--канале за всю историю? Покажите сводную таблицу «канал × статус» с долями в процентах.

[sql/02-metriki.sql](sql/training<4>m2analyse.sql)

--Результаты запроса:
[Face Care	46.4	53.6]
[Bedding	43.5	56.5]
[Bath	43.2	56.8]
[Speakers	43.1	56.9]
[Smart Lighting	42.8	57.2]
[Tablets	42.7	57.3]
[Small Appliances	42.2	57.8]
[Children's Books	41.1	58.9]
[Smart Security	40.8	59.2]
[Cookware	40.7	59.3]
[Smartphones	40.7	59.3]
[Makeup	40.6	59.4]
[Body Care	39.2	60.8]
[Hair Care	39.0	61.0]
[Cables & Adapters	38.9	61.1]
[Self-Development	38.9	61.1]
[Business Books	38.8	61.2]
[Camping	38.7	61.3]
[Fiction	37.9	62.1]
[Furniture	37.3	62.7]
[Headphones	35.6	64.4]
[Yoga & Pilates	35.0	65.0]
[Strength Training	33.3	66.7]
[Cycling	33.0	67.0]

--комментарий: в категории Face Care самый высокий процент возвратов и отмен.
--в категории Bedding самый высокий процент возвратов и отмен.
--в категории Bath самый высокий процент возвратов и отмен.
--в категории Speakers самый высокий процент возвратов и отмен.
--в категории Smart Lighting самый высокий процент возвратов и отмен.
--в категории Tablets самый высокий процент возвратов и отмен.
--в категории Small Appliances самый высокий процент возвратов и отмен.
--в категории Children's Books самый высокий процент возвратов и отмен.

-- № 6. Клиенты и товары без продаж
SELECT count(*) AS never_bought_customers
from lumen.customers AS cu
left join lumen.orders AS o
       on o.customer_id = cu.customer_id
where o.order_id IS null;

SELECT count(*) AS never_sold_products
from lumen.products AS p
left join lumen.order_items AS oi
       on oi.product_id = p.product_id
where p.is_active
  and oi.product_id IS null;

--Вопрос: Найди количество клиентов, которые никогда не совершали покупок, 
--и количество товаров, которые никогда не продавались.

[sql/02-metriki.sql](sql/training<4>m2analyse.sql)

--Результаты запроса:
[7900]
[116]

--комментарий: в базе данных есть 7900 клиент, который никогда не совершал покупок,
--и 116 товаров, которые никогда не продавались.



-- № 7. Выручка по городам
select o.city,
	   round(sum(oi.quantity * oi.item_price_usd), 2) as revenue_usd,
	   round(100.0 * sum(oi.quantity * oi.item_price_usd)
             / sum(sum(oi.quantity * oi.item_price_usd)) OVER (), 2) as share_pct
from lumen.order_items as oi
join lumen.orders as o
  on oi.order_id=o.order_id
where o.status = 'completed'
	and o.order_ts >= current_date - interval '1 year'
group by o.city
order by revenue_usd desc;

--Вопрос: Покажи долю городов по выручке в процентах. Сортируй по выручке.

[sql/02-metriki.sql](sql/training<4>m2analyse.sql)

Amsterdam	88859.00	14.63
Vienna	78805.40	12.98
Berlin	76655.33	12.62
Madrid	76217.95	12.55
Prague	74397.49	12.25
Rome	72851.52	12.00
Paris	71687.21	11.81
London	67702.07	11.15
Rome	65437.29	10.77

--комментарий: по выручке самые большие объемы продаж в городах Amsterdam, Vienna, Berlin, Madrid, Prague, Rome, Paris, London.

-- № 8. Расходы и CAC каналов
-- Вставьте ваш запрос.
with spend as (
    select channel,
           sum(spend_usd) as spend_usd
    from lumen.marketing_spend
    where month >= date_trunc('month', current_date - interval '1 year')
      and month <  date_trunc('month', current_date)
    group by channel
),
first_buy as (
    select customer_id,
           min(order_ts) as first_ts
    from lumen.orders
    where status = 'completed'
    group by customer_id
),
new_buyers as (
    select c.first_channel as channel,
           count(*) as new_buyers
    from first_buy as fb
    join lumen.customers as c
      on fb.customer_id = c.customer_id
    where fb.first_ts >= date_trunc('month', current_date - interval '1 year')
      and fb.first_ts <  date_trunc('month', current_date)
    group by c.first_channel
)
select s.channel,
       s.spend_usd,
       coalesce(nb.new_buyers, 0)  as new_buyers,
       round(s.spend_usd / nullif(nb.new_buyers, 0), 2) as cac_usd
from spend AS s
left join new_buyers as nb on nb.channel = s.channel
order by cac_usd;


--Вопрос: Покажи CAC по каналам. Сортируй по CAC.

[sql/02-metriki.sql](sql/training<4>m2analyse.sql)

--Результаты запроса:
[social_ads    14868.00    807    18.42]
[email    5192.00    216    24.04]
[search_ads    28320.00    829    34.16]

--комментарий: по CAC самые большие расходы в каналах social_ads, email, search_ads.

