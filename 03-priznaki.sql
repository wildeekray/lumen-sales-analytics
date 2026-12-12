--№ 9. Выручка по месяцам
with monthly as (
    select date_trunc('month', o.order_ts)::date as month,
           count(distinct o.order_id)            as orders
    from lumen.orders o
    join lumen.order_items oi on oi.order_id = o.order_id
    where o.status = 'completed'
    group by 1
),
last_year as (
    select *
    from monthly
    where month > (select max(month) from monthly) - interval '12 months'
)
--количество заказов за последние 3года
select count(*)                                                         as months_cnt,
       sum(orders) filter (where extract(month from month) in (11, 12)) as nov_dec_orders,
       sum(orders)                                                      as year_orders,
       round(100.0 * sum(orders) filter (where extract(month from month) in (11, 12))
             / sum(orders), 1)                                           as nov_dec_share_pct
from last_year;
--доля заказов в ноябре и декабре за последние 3года
select month,
       orders,
       revenue_usd,
       round(100.0 * revenue_usd / sum(revenue_usd) over(), 1) as share_of_total_pct
from monthly
ORDER BY month;

--Вопрос: Найди количество заказов за последние 3года, количество заказов в ноябре и декабре за последние 3года, 
--и долю заказов в ноябре и декабре за последние 3года в процентах.

[sql/03-priznaki.sql](sql/training<4>m2analyse.sql)

комментарий:  Выручка и количество заказов растут, особенно в ноябре 
и декабре. В эти месяцы наблюдается сезонный пик продаж
-- № 10. Уснувшие клиенты
with buyers as (
	  select c.customer_id,
	  	not exists(
	  		select 1
	  		from lumen.orders as o2
	  		where o2.customer_id= c.customer_id
	  		  and o2.status='completed'
	  		  and o2.order_ts >= '2026-04-01'
	 	 ) as is_dormant
	  from lumen.customers c
	  where exists(
	  		  select 1
	  		  from lumen.orders o
	  		  where o.customer_id=c.customer_id
	  		  and o.status='completed'
	  )  
) 
select count(*) filter(where is_dormant)      as  dormant_customers,
	   count(*)                as    total_buyers,
       round(100.0 * count(*) filter(where is_dormant)/count(*), 1)    as   dormant_share_pct
from buyers;

--Вопрос: Найди количество уснувших клиентов, количество клиентов, которые совершили покупки, 
--и долю уснувших клиентов в процентах.

[sql/03-priznaki.sql](sql/training<4>m2analyse.sql)

--Результаты запроса:
[16352	20100	81.4]

--комментарий: в базе данных есть 16352 уснувших клиентов,
--в базе данных есть 20100 клиентов, которые совершили покупки,
--доля уснувших клиентов составляет 81.4%.

рекомендация: проанализировать причины уснувших клиентов и предложить меры по их предупреждению.
-- № 11. Размеры когорт
 with firts_buy as(
 		select customer_id,
 		     min(order_ts)  as first_ts
 		from lumen.orders o 
 		where status='completed'
 		group by customer_id 
 )
 select date_trunc('month', first_ts)::date   as   cohort_month,
 		count(*) as cohort_size
 from firts_buy
 where first_ts >= date '2025-07-01'
     and first_ts < date '2026-07-01'
 group by 1
 order by 1;

 --Вопрос: Найди количество клиентов, которые совершили первую покупку в каждом месяце за последние 12 месяцев.

 [sql/03-priznaki.sql](sql/training<4>m2analyse.sql)

 --Результаты запроса:
"cohort_month","cohort_size"
2025-07-01,1175
2025-08-01,1040
2025-09-01,1086
2025-10-01,1096
2025-11-01,1556
2025-12-01,1470
2026-01-01,544
2026-02-01,417
2026-03-01,438
2026-04-01,359
2026-05-01,381
2026-06-01,338

комментарий: Количество клиентов, совершивших первую покупку, резко снизилось:
 с 1 175 в июле 2025 года до 338 в июне 2026 года.

рекомендация: проанализировать причины первой покупки клиентов и предложить меры по их увеличению.



-- № 12. Источники трафика(hard one)
#Топ-5 источников по сессиям + сколько строк с меткой не распарсилось
with structured as (
    select case when utm_raw is not null then '(no utm)'
                else substring(utm_raw from '(?i)utm_source=([^&#\s]+)')
           end as utm_source
    from lumen.web_sessions
)
select utm_source,
       count(*) as sessions,
       round(100.0 * count(*) / sum(count(*)) over (), 1) as share_pct
from parsed
where utm_source is not null
group by utm_source
order by sessions desc
limit 5;


#Топ-5 источников по сессиям + сколько строк с меткой не распарсилось
WITH parsed AS (
    SELECT CASE
             WHEN utm_raw IS NULL                   THEN '(no utm)'
             WHEN utm_raw ~* 'utm_source=[^&#\s]+'  THEN substring(utm_raw from '(?i)utm_source=([^&#\s]+)')
             WHEN utm_raw ~* 'utm_source='          THEN '(empty source)'
             ELSE '(no source key)'
           END AS utm_source
    FROM lumen.web_sessions
)
SELECT utm_source,
       count(*) AS sessions,
       round(100.0 * count(*) / sum(count(*)) OVER (), 1) AS share_pct
FROM parsed
GROUP BY utm_source
ORDER BY sessions DESC;

##Источники трафика из utm_raw
WITH structured AS (
    SELECT CASE
             WHEN utm_raw IS NULL                   THEN '(no utm)'
             WHEN utm_raw ~* 'utm_source=[^&#\s]+'  THEN substring(utm_raw from '(?i)utm_source=([^&#\s]+)')
             WHEN utm_raw ~* 'utm_source='          THEN '(empty source)'
             ELSE '(no source key)'
           END AS utm_source
    FROM lumen.web_sessions
)
SELECT utm_source,
       count(*) AS sessions,
       round(100.0 * count(*) / sum(count(*)) OVER (), 1) AS share_pct
FROM structured
GROUP BY utm_source
ORDER BY sessions DESC;


комментарий: наиболее часто используемыми источниками трафика являются:
- google
- facebook
- newsletter
- instagram
- partner
- (empty source)
- (no source key)

рекомендация: проанализировать причины использования этих источников трафика и предложить меры по их увеличению.