# SQL Query Results

### Q1: Overall KPIs

```sql
SELECT COUNT(*) AS orders, ROUND(SUM(revenue),0) AS revenue, ROUND(SUM(profit),0) AS profit,
       ROUND(100.0*SUM(profit)/SUM(revenue),1) AS margin_pct
FROM orders;
```

|   orders |     revenue |   profit |   margin_pct |
|---------:|------------:|---------:|-------------:|
|     5000 | 2.60819e+06 |   772198 |         29.6 |


### Q2: Revenue and profit by region (GROUP BY + ORDER BY)

```sql
SELECT region, ROUND(SUM(revenue),0) AS revenue, ROUND(SUM(profit),0) AS profit
FROM orders GROUP BY region ORDER BY revenue DESC;
```

| region   |   revenue |   profit |
|:---------|----------:|---------:|
| South    |    763780 |   221314 |
| West     |    760821 |   226186 |
| North    |    594712 |   181287 |
| East     |    488875 |   143412 |


### Q3: Categories with more than 1M revenue (HAVING)

```sql
SELECT category, ROUND(SUM(revenue),0) AS revenue
FROM orders GROUP BY category HAVING SUM(revenue) > 1000000;
```

| category    |     revenue |
|:------------|------------:|
| Electronics | 1.51434e+06 |


### Q4: Monthly revenue trend

```sql
SELECT strftime('%Y-%m', order_date) AS month, ROUND(SUM(revenue),0) AS revenue
FROM orders GROUP BY month ORDER BY month LIMIT 12;
```

| month   |   revenue |
|:--------|----------:|
| 2024-01 |     90711 |
| 2024-02 |     76586 |
| 2024-03 |    134647 |
| 2024-04 |    103944 |
| 2024-05 |    104937 |
| 2024-06 |     81975 |
| 2024-07 |    118958 |
| 2024-08 |    119784 |
| 2024-09 |     91630 |
| 2024-10 |    100953 |
| 2024-11 |    130414 |
| 2024-12 |    143188 |


### Q5: Revenue by customer gender and age group (JOIN + CASE)

```sql
SELECT c.gender,
       CASE WHEN c.age < 25 THEN '18-24' WHEN c.age < 35 THEN '25-34'
            WHEN c.age < 50 THEN '35-49' ELSE '50+' END AS age_group,
       COUNT(*) AS orders, ROUND(AVG(o.revenue),0) AS avg_order_value
FROM orders o JOIN customers c ON c.customer_id = o.customer_id
GROUP BY c.gender, age_group ORDER BY c.gender, age_group;
```

| gender   | age_group   |   orders |   avg_order_value |
|:---------|:------------|---------:|------------------:|
| Female   | 18-24       |      444 |               509 |
| Female   | 25-34       |      338 |               562 |
| Female   | 35-49       |      589 |               520 |
| Female   | 50+         |     1073 |               509 |
| Male     | 18-24       |      334 |               528 |
| Male     | 25-34       |      450 |               467 |
| Male     | 35-49       |      816 |               528 |
| Male     | 50+         |      956 |               547 |


### Q6: Top 10 customers by lifetime revenue

```sql
SELECT c.customer_id, c.name, COUNT(*) AS orders, ROUND(SUM(o.revenue),0) AS lifetime_revenue
FROM orders o JOIN customers c ON c.customer_id = o.customer_id
GROUP BY c.customer_id ORDER BY lifetime_revenue DESC LIMIT 10;
```

|   customer_id | name          |   orders |   lifetime_revenue |
|--------------:|:--------------|---------:|-------------------:|
|          1311 | Customer 1311 |       11 |              10871 |
|          1367 | Customer 1367 |       10 |              10870 |
|          1047 | Customer 1047 |       14 |              10669 |
|          1610 | Customer 1610 |       12 |               9964 |
|          1569 | Customer 1569 |       11 |               9927 |
|          1654 | Customer 1654 |        9 |               9627 |
|          1553 | Customer 1553 |        6 |               9487 |
|          1549 | Customer 1549 |       11 |               9400 |
|          1040 | Customer 1040 |        9 |               9388 |
|          1791 | Customer 1791 |       10 |               9248 |


### Q7: Customers who never placed an order (LEFT JOIN + IS NULL)

```sql
SELECT COUNT(*) AS customers_without_orders
FROM customers c LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL;
```

|   customers_without_orders |
|---------------------------:|
|                          2 |


### Q8: Top 2 cities by revenue within each region (CTE + window function)

```sql
WITH city_rev AS (
    SELECT region, city, SUM(revenue) AS revenue FROM orders GROUP BY region, city
), ranked AS (
    SELECT *, RANK() OVER (PARTITION BY region ORDER BY revenue DESC) AS rnk FROM city_rev
)
SELECT region, city, ROUND(revenue,0) AS revenue, rnk FROM ranked WHERE rnk <= 2 ORDER BY region, rnk;
```

| region   | city        |   revenue |   rnk |
|:---------|:------------|----------:|------:|
| East     | Bhubaneswar |    168083 |     1 |
| East     | Patna       |    163453 |     2 |
| North    | Delhi       |    211175 |     1 |
| North    | Chandigarh  |    201524 |     2 |
| South    | Chennai     |    271924 |     1 |
| South    | Bengaluru   |    249650 |     2 |
| West     | Ahmedabad   |    255617 |     1 |
| West     | Mumbai      |    253583 |     2 |


### Q9: Month-over-month revenue growth (LAG window function)

```sql
WITH m AS (
    SELECT strftime('%Y-%m', order_date) AS month, SUM(revenue) AS revenue FROM orders GROUP BY month
)
SELECT month, ROUND(revenue,0) AS revenue,
       ROUND(100.0*(revenue - LAG(revenue) OVER (ORDER BY month)) / LAG(revenue) OVER (ORDER BY month),1) AS mom_growth_pct
FROM m ORDER BY month LIMIT 12;
```

| month   |   revenue |   mom_growth_pct |
|:--------|----------:|-----------------:|
| 2024-01 |     90711 |            nan   |
| 2024-02 |     76586 |            -15.6 |
| 2024-03 |    134647 |             75.8 |
| 2024-04 |    103944 |            -22.8 |
| 2024-05 |    104937 |              1   |
| 2024-06 |     81975 |            -21.9 |
| 2024-07 |    118958 |             45.1 |
| 2024-08 |    119784 |              0.7 |
| 2024-09 |     91630 |            -23.5 |
| 2024-10 |    100953 |             10.2 |
| 2024-11 |    130414 |             29.2 |
| 2024-12 |    143188 |              9.8 |


### Q10: Running (cumulative) revenue by month

```sql
WITH m AS (
    SELECT strftime('%Y-%m', order_date) AS month, SUM(revenue) AS revenue FROM orders GROUP BY month
)
SELECT month, ROUND(revenue,0) AS revenue, ROUND(SUM(revenue) OVER (ORDER BY month),0) AS cumulative_revenue
FROM m ORDER BY month LIMIT 12;
```

| month   |   revenue |   cumulative_revenue |
|:--------|----------:|---------------------:|
| 2024-01 |     90711 |      90711           |
| 2024-02 |     76586 |     167297           |
| 2024-03 |    134647 |     301943           |
| 2024-04 |    103944 |     405887           |
| 2024-05 |    104937 |     510824           |
| 2024-06 |     81975 |     592799           |
| 2024-07 |    118958 |     711757           |
| 2024-08 |    119784 |     831541           |
| 2024-09 |     91630 |     923171           |
| 2024-10 |    100953 |          1.02412e+06 |
| 2024-11 |    130414 |          1.15454e+06 |
| 2024-12 |    143188 |          1.29773e+06 |


### Q11: Customer segmentation: repeat vs one-time buyers (subquery)

```sql
SELECT CASE WHEN n >= 5 THEN 'Loyal (5+ orders)' WHEN n >= 2 THEN 'Repeat (2-4)' ELSE 'One-time' END AS segment,
       COUNT(*) AS customers, ROUND(AVG(spend),0) AS avg_spend
FROM (SELECT customer_id, COUNT(*) AS n, SUM(revenue) AS spend FROM orders GROUP BY customer_id)
GROUP BY segment ORDER BY avg_spend DESC;
```

| segment           |   customers |   avg_spend |
|:------------------|------------:|------------:|
| Loyal (5+ orders) |         611 |        3727 |
| Repeat (2-4)      |         177 |        1829 |
| One-time          |          10 |         743 |


### Q12: Discount impact on profit margin

```sql
SELECT discount, COUNT(*) AS orders, ROUND(100.0*SUM(profit)/SUM(revenue),1) AS margin_pct
FROM orders GROUP BY discount ORDER BY discount;
```

|   discount |   orders |   margin_pct |
|-----------:|---------:|-------------:|
|       0    |     1985 |         34.3 |
|       0.05 |     1006 |         30.9 |
|       0.1  |     1002 |         26.1 |
|       0.15 |      522 |         23.1 |
|       0.2  |      485 |         18.4 |

