-- № 1. Статусы заказов
select status,
	count(*) as orders_cnt,
	ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER(), 1) AS share_pct
from lumen.orders 
group by status
order by orders_cnt;
--Вопрос:Сгруппировать строки по status, вывести название (status), 
--количество заказов (orders_cnt) и долю в процентах (share_pct).
[sql/01-osmotr.sql](sql/training<4>m2analyse.sql)

--Из каждых 100 заказов примерно 65 завершаются покупкой. 
--Чтобы понять, где теряются остальные, я бы отдельно проверил(а) причины отмен заказов на этапе 
--оформления и скорость обработки зависших заявок.


-- № 2. Период данных
select
min(signup_date) as first_order_ts,
max(signup_date) as last_order_ts
from lumen.customers ;

--Вопрос: За какой период у нас данные: первый и 
--последний заказ (timestamp)?
[sql/01-osmotr.sql](sql/training<4>m2analyse.sql)
--Прежде чем сравнивать динамику по месяцам, я бы проверил(а), нет ли 
--пропусков внутри периода и не обрезан ли последний месяц: неполный месяц 
--занизит его показатели.


-- № 3. Самые дорогие активные товары
SELECT product_name, unit_price_usd
FROM lumen.products
ORDER BY unit_price_usd DESC, product_name
LIMIT 10;

--Вопрос: Выведите 10 самых дорогих активных товаров.
[sql/01-osmotr.sql](sql/training<4>m2analyse.sql)
--Среди самых дорогих активных товаров нет продуктов, которые я бы рекомендовала добавить в ассортимент: 
--они не выделяются своей ценовой привлекательностью.
--Я бы проверил(а) возможность повышения цен на эти товары, а также проверил(а) возможность 
--их замены на более доступные варианты.



