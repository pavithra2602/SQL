-- ============================================================
-- SQL Analysis: 12 business questions, easy -> advanced
-- Each block starts with "-- Q<number>:" (run_queries.py uses this)
-- ============================================================

-- Q1: Overall KPIs
SELECT COUNT(*) AS orders, ROUND(SUM(revenue),0) AS revenue, ROUND(SUM(profit),0) AS profit,
       ROUND(100.0*SUM(profit)/SUM(revenue),1) AS margin_pct
FROM orders;

-- Q2: Revenue and profit by region (GROUP BY + ORDER BY)
SELECT region, ROUND(SUM(revenue),0) AS revenue, ROUND(SUM(profit),0) AS profit
FROM orders GROUP BY region ORDER BY revenue DESC;

-- Q3: Categories with more than 1M revenue (HAVING)
SELECT category, ROUND(SUM(revenue),0) AS revenue
FROM orders GROUP BY category HAVING SUM(revenue) > 1000000;

-- Q4: Monthly revenue trend
SELECT strftime('%Y-%m', order_date) AS month, ROUND(SUM(revenue),0) AS revenue
FROM orders GROUP BY month ORDER BY month LIMIT 12;

-- Q5: Revenue by customer gender and age group (JOIN + CASE)
SELECT c.gender,
       CASE WHEN c.age < 25 THEN '18-24' WHEN c.age < 35 THEN '25-34'
            WHEN c.age < 50 THEN '35-49' ELSE '50+' END AS age_group,
       COUNT(*) AS orders, ROUND(AVG(o.revenue),0) AS avg_order_value
FROM orders o JOIN customers c ON c.customer_id = o.customer_id
GROUP BY c.gender, age_group ORDER BY c.gender, age_group;

-- Q6: Top 10 customers by lifetime revenue
SELECT c.customer_id, c.name, COUNT(*) AS orders, ROUND(SUM(o.revenue),0) AS lifetime_revenue
FROM orders o JOIN customers c ON c.customer_id = o.customer_id
GROUP BY c.customer_id ORDER BY lifetime_revenue DESC LIMIT 10;

-- Q7: Customers who never placed an order (LEFT JOIN + IS NULL)
SELECT COUNT(*) AS customers_without_orders
FROM customers c LEFT JOIN orders o ON o.customer_id = c.customer_id
WHERE o.order_id IS NULL;

-- Q8: Top 2 cities by revenue within each region (CTE + window function)
WITH city_rev AS (
    SELECT region, city, SUM(revenue) AS revenue FROM orders GROUP BY region, city
), ranked AS (
    SELECT *, RANK() OVER (PARTITION BY region ORDER BY revenue DESC) AS rnk FROM city_rev
)
SELECT region, city, ROUND(revenue,0) AS revenue, rnk FROM ranked WHERE rnk <= 2 ORDER BY region, rnk;

-- Q9: Month-over-month revenue growth (LAG window function)
WITH m AS (
    SELECT strftime('%Y-%m', order_date) AS month, SUM(revenue) AS revenue FROM orders GROUP BY month
)
SELECT month, ROUND(revenue,0) AS revenue,
       ROUND(100.0*(revenue - LAG(revenue) OVER (ORDER BY month)) / LAG(revenue) OVER (ORDER BY month),1) AS mom_growth_pct
FROM m ORDER BY month LIMIT 12;

-- Q10: Running (cumulative) revenue by month
WITH m AS (
    SELECT strftime('%Y-%m', order_date) AS month, SUM(revenue) AS revenue FROM orders GROUP BY month
)
SELECT month, ROUND(revenue,0) AS revenue, ROUND(SUM(revenue) OVER (ORDER BY month),0) AS cumulative_revenue
FROM m ORDER BY month LIMIT 12;

-- Q11: Customer segmentation: repeat vs one-time buyers (subquery)
SELECT CASE WHEN n >= 5 THEN 'Loyal (5+ orders)' WHEN n >= 2 THEN 'Repeat (2-4)' ELSE 'One-time' END AS segment,
       COUNT(*) AS customers, ROUND(AVG(spend),0) AS avg_spend
FROM (SELECT customer_id, COUNT(*) AS n, SUM(revenue) AS spend FROM orders GROUP BY customer_id)
GROUP BY segment ORDER BY avg_spend DESC;

-- Q12: Discount impact on profit margin
SELECT discount, COUNT(*) AS orders, ROUND(100.0*SUM(profit)/SUM(revenue),1) AS margin_pct
FROM orders GROUP BY discount ORDER BY discount;
