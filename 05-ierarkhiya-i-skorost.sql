-- № 17. Корневые категории и маржа
WITH RECURSIVE tree AS (
    SELECT category_id, category_id AS root_id, 1 AS depth
    FROM lumen.categories
    WHERE parent_category_id IS NULL
    UNION ALL
    SELECT c.category_id, t.root_id, t.depth + 1
    FROM lumen.categories c
    JOIN tree t ON c.parent_category_id = t.category_id
    WHERE t.depth < 10
),
sales AS (
    SELECT p.category_id,
           SUM(oi.quantity * oi.item_price_usd) AS revenue_usd,
           SUM(oi.quantity * (oi.item_price_usd - p.unit_price_usd)) AS margin
    FROM lumen.orders o
    JOIN lumen.order_items oi ON oi.order_id = o.order_id
    JOIN lumen.products p ON p.product_id = oi.product_id
    WHERE o.status = 'completed'
    GROUP BY p.category_id
)
SELECT c.category_id, c.category_name,
       ROUND(s.revenue_usd, 2) AS revenue,
       ROUND(s.margin, 2) AS margin
FROM lumen.categories c
JOIN sales s ON s.category_id = c.category_id
WHERE NOT EXISTS (SELECT 1 FROM lumen.categories k
                  WHERE k.parent_category_id = c.category_id)
  AND s.margin < 0;



-- № 18. Оптимизация истории визитов
-- Временная копия: в учебной базе исходная таблица доступна только для чтения.
CREATE TEMP TABLE ws AS SELECT * FROM lumen.web_sessions;
ANALYZE ws;

CREATE INDEX ws_idx ON ws (customer_id, session_ts);

SELECT session_ts, device, landing_page
FROM ws
WHERE customer_id = 18443
  AND session_ts >= '2025-07-01'
ORDER BY session_ts DESC;

