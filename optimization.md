# № 18. История визитов клиента

## Условия измерения

- PostgreSQL 17.12 on x86_64-pc-linux-musl, compiled by gcc (Alpine 15.2.0) 15.2.0, 64-bit
- База `training`, временная копия `ws` таблицы `lumen.web_sessions`, 1 200 000 строк.
- Оба замера сделаны через `EXPLAIN (ANALYZE, BUFFERS)` в одной сессии, на одной и той же копии.

```sql
CREATE TEMP TABLE ws AS SELECT * FROM lumen.web_sessions;
ANALYZE ws;
```

## До изменения

```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT session_ts, device, landing_page
FROM ws
WHERE customer_id = 18443
  AND DATE(session_ts) >= '2025-07-01'
ORDER BY session_ts DESC;
```

```text
Sort  (cost=38280.10..38280.12 rows=7 width=34) (actual time=39.521..39.523 rows=23 loops=1)
  Sort Key: session_ts DESC
  Sort Method: quicksort  Memory: 26kB
  Buffers: local read=17280 written=976
  ->  Seq Scan on ws  (cost=0.00..38280.00 rows=7 width=34) (actual time=23.236..39.494 rows=23 loops=1)
        Filter: ((customer_id = 18443) AND (date(session_ts) >= '2025-07-01'::date))
        Rows Removed by Filter: 1199977
        Buffers: local read=17280 written=976
Planning:
  Buffers: shared hit=16
Planning Time: 0.123 ms
Execution Time: 39.540 ms
```

**Execution Time до: 39.540 ms**

## Диагноз и изменение

1. **Нет подходящего индекса.** `Seq Scan on ws` читает всю таблицу: 17 280 страниц (около 135 МБ), 1 199 977 строк отброшено ради 23 нужных.
2. **Функция над столбцом.** Условие `DATE(session_ts) >= '2025-07-01'` не позволяет использовать обычный индекс по `session_ts`.

```sql
CREATE INDEX ws_idx ON ws (customer_id, session_ts);
```

В запросе `DATE(session_ts)` заменено на `session_ts`. В индексе сначала стоит `customer_id` (поиск по равенству), затем `session_ts` (диапазон дат и сортировка).

## После изменения

```sql
EXPLAIN (ANALYZE, BUFFERS)
SELECT session_ts, device, landing_page
FROM ws
WHERE customer_id = 18443
  AND session_ts >= '2025-07-01'
ORDER BY session_ts DESC;
```

```text
Index Scan Backward using ws_idx on ws  (cost=0.43..27.39 rows=10 width=34) (actual time=0.026..0.063 rows=23 loops=1)
  Index Cond: ((customer_id = 18443) AND (session_ts >= '2025-07-01 00:00:00'::timestamp without time zone))
  Buffers: local hit=2 read=24
Planning:
  Buffers: shared hit=21, local read=1
Planning Time: 0.250 ms
Execution Time: 0.080 ms
```

**Execution Time после: 0.080 ms**

Проверка результата: запрос до и после возвращает 23 строки.

## Вывод

Ускорение: 39.540 / 0.080 ≈ **494 раза** (требовалось не менее 10).

Вместо `Seq Scan` и отдельной сортировки теперь `Index Scan Backward using ws_idx`: индекс уже упорядочен по дате внутри клиента и читается с конца. Прочитано 26 страниц вместо 17 280.

Из каждых 100 мс прежнего времени запроса осталось около 0,2 мс. Дальше я бы проверил(а), почему карточка открывается «по полминуты», если запрос даже до изменения выполнялся около 40 мс: другие запросы карточки, сеть и приложение. Изменение проверено на копии; на рабочей `lumen.web_sessions` индекс должен создать владелец таблицы.
