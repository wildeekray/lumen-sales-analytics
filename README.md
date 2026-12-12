# lumen-sales-analytics
# Lumen Sales Analytics

**SQL-based sales analytics project using PostgreSQL**

## Overview

Lumen Sales Analytics is an SQL analytics project focused on exploring sales data, evaluating business performance, and extracting actionable insights from a retail database.

The project uses PostgreSQL to analyze customer behavior, sales performance, product revenue, acquisition channels, and customer retention. It also explores advanced SQL techniques, including Common Table Expressions (CTEs), window functions, recursive queries, and query optimization.

The main goal is to transform raw business data into meaningful insights that can support better business decisions.

## Objectives

- Explore and understand the structure and quality of sales data.
- Analyze revenue, orders, customers, and product performance.
- Evaluate customer acquisition channels.
- Identify purchasing patterns and seasonal trends.
- Measure customer retention and cohort performance.
- Apply advanced SQL techniques to solve analytical problems.
- Improve query performance through indexing and execution plan analysis.

## Tech Stack

- **Database:** PostgreSQL 17
- **Language:** SQL
- **Tools:** SQL client, `EXPLAIN ANALYZE`
- **Techniques:** CTEs, window functions, aggregations, joins, recursive queries, indexing

## Project Structure

| File | Description |
|---|---|
| `01-osmotr.sql` | Initial data exploration and database overview |
| `02-metriki.sql` | Business metrics and sales performance |
| `03-priznaki.sql` | Customer segmentation, cohorts, and analytical queries |
| `04-okna.sql` | Window functions, rankings, retention, and sales dynamics |
| `05-ierarkhiya-i-skorost.sql` | Recursive queries, category hierarchy, and performance optimization |
| `REPORT.md` | Analytical results and business recommendations |
| `optimization.md` | Query optimization experiment and performance comparison |

## Key Analysis Areas

### 1. Sales Performance
- Order status distribution.
- Revenue and order volume.
- Average order value.
- Monthly sales dynamics.
- Seasonal sales patterns.

### 2. Customer Analytics
- Customer acquisition channels.
- First-purchase cohorts.
- Dormant customer identification.
- Customer retention analysis.
- Latest customer address identification.

### 3. Product Analytics
- Top-selling products by city.
- Product revenue analysis.
- Category performance.
- Revenue and margin analysis.

### 4. Advanced SQL
- Common Table Expressions (CTEs).
- Window functions (`ROW_NUMBER`, `LAG`, `AVG OVER`).
- Conditional aggregation and filtering.
- Recursive CTEs.
- Ranking and cohort analysis.

### 5. Query Optimization

The project includes a practical query optimization experiment using PostgreSQL execution plans.

A composite index on `(customer_id, session_ts)` was introduced, and the date condition was rewritten to allow index usage.

**Performance comparison:**

| Metric | Before | After |
|---|---:|---:|
| Execution time | 39.54 ms | 0.08 ms |
| Query plan | Sequential Scan | Index Scan |

This reduced execution time by approximately **99.8%**.

## Key Findings

The analysis identified several business patterns:

- Completed orders account for approximately 90% of all orders.
- Organic traffic generates the highest revenue among acquisition channels.
- Sales activity increases significantly during November and December.
- The number of new customers shows a declining trend across the analyzed cohorts.
- Customer dormancy and retention represent important areas for further investigation.

## Repository Documentation

- [Analytical Report](REPORT.md) — query results, findings, and business recommendations.
- [Optimization Experiment](optimization.md) — execution plans and performance improvements.

## How to Use

1. Clone the repository:

   ```bash
   git clone https://github.com/wildeekray/lumen-sales-analytics.git
   ```

2. Open the project in your preferred PostgreSQL client.

3. Connect to a PostgreSQL database containing the `lumen` schema.

4. Execute the SQL scripts in numerical order.

5. Review `REPORT.md` for analytical results and business conclusions.

**Note:** The project uses an existing training database. The database itself is not included in this repository.

## Author

Created by **Aziza Sagyntai**.

This project demonstrates practical SQL skills, analytical thinking, and the ability to translate business questions into data-driven insights.
