show tables;

-- 1. Top 10 aisles with highest number of products
SELECT
a.aisle,
COUNT(p.product_id) AS total_products
FROM products p
JOIN aisles a
ON p.aisle_id = a.aisle_id
GROUP BY a.aisle
ORDER BY total_products DESC
LIMIT 10;

-- 2. Number of unique departments
SELECT COUNT(DISTINCT department_id) AS total_departments
FROM departments;

-- 3. Distribution of products across departments
SELECT
d.department,
COUNT(p.product_id) AS total_products
FROM products p
JOIN departments d
ON p.department_id = d.department_id
GROUP BY d.department
ORDER BY total_products DESC;

-- 4. Top 10 products with highest reorder rates
SELECT
p.product_name,
ROUND(AVG(opt.reordered)*100,2) AS reorder_rate
FROM order_products_train opt
JOIN products p
ON opt.product_id = p.product_id
GROUP BY p.product_name
ORDER BY reorder_rate DESC
LIMIT 10; 

-- 5. Unique users who placed orders
SELECT COUNT(DISTINCT user_id) AS total_users
FROM orders;

-- 6. Average days between orders for each user
SELECT
user_id,
ROUND(AVG(days_since_prior_order),2) AS avg_days
FROM orders
GROUP BY user_id;

-- 7. Peak order hours
SELECT
order_hour_of_day,
COUNT(*) AS total_orders
FROM orders
GROUP BY order_hour_of_day
ORDER BY total_orders DESC;

-- 8. Order volume by day of week
SELECT
order_dow,
COUNT(*) AS total_orders
FROM orders
GROUP BY order_dow
ORDER BY order_dow;

-- 9. Top 10 most ordered products
SELECT
p.product_name,
COUNT(*) AS total_orders
FROM order_products_train opt
JOIN products p
ON opt.product_id = p.product_id
GROUP BY p.product_name
ORDER BY total_orders DESC
LIMIT 10;

-- 10. Users who placed orders in each department
SELECT
d.department,
COUNT(DISTINCT o.user_id) AS total_users
FROM orders o
JOIN order_products_train opt
ON o.order_id = opt.order_id
JOIN products p
ON opt.product_id = p.product_id
JOIN departments d
ON p.department_id = d.department_id
GROUP BY d.department;

-- 11. Average products per order
SELECT
ROUND(AVG(product_count),2) AS avg_products_per_order
FROM
(
SELECT
order_id,
COUNT(product_id) AS product_count
FROM order_products_train
GROUP BY order_id
) t;

-- 12. Most reordered product in each department
SELECT
    t.department,
    t.product_name,
    t.total_reorders
FROM
(
    SELECT
        d.department,
        p.product_name,
        SUM(opt.reordered) AS total_reorders
    FROM order_products_train opt
    JOIN products p
        ON opt.product_id = p.product_id
    JOIN departments d
        ON p.department_id = d.department_id
    GROUP BY d.department, p.product_name
) t
JOIN
(
    SELECT
        department,
        MAX(total_reorders) AS max_reorders
    FROM
    (
        SELECT
            d.department,
            p.product_name,
            SUM(opt.reordered) AS total_reorders
        FROM order_products_train opt
        JOIN products p
            ON opt.product_id = p.product_id
        JOIN departments d
            ON p.department_id = d.department_id
        GROUP BY d.department, p.product_name
    ) x
    GROUP BY department
) m
ON t.department = m.department
AND t.total_reorders = m.max_reorders;

-- 13. Products reordered more than once
SELECT COUNT(*) AS total_products
FROM
(
SELECT product_id
FROM order_products_train
GROUP BY product_id
HAVING SUM(reordered) > 1
) t;

-- 14. Average products added to cart per order
SELECT
ROUND(AVG(add_to_cart_order),2) AS avg_cart_position
FROM order_products_train;

-- 15. Orders by hour of day
SELECT
order_hour_of_day,
COUNT(*) AS total_orders
FROM orders
GROUP BY order_hour_of_day
ORDER BY order_hour_of_day;

-- 16. Distribution of order sizes
SELECT
order_id,
COUNT(product_id) AS order_size
FROM order_products_train
GROUP BY order_id
ORDER BY order_size DESC;

-- 17. Average reorder rate by aisle
SELECT
a.aisle,
ROUND(AVG(opt.reordered)*100,2) AS reorder_rate
FROM order_products_train opt
JOIN products p
ON opt.product_id = p.product_id
JOIN aisles a
ON p.aisle_id = a.aisle_id
GROUP BY a.aisle
ORDER BY reorder_rate DESC;

-- 18. Average order size by day of week
SELECT
order_dow,
ROUND(AVG(product_count),2) AS avg_order_size
FROM
(
SELECT
o.order_id,
o.order_dow,
COUNT(opt.product_id) AS product_count
FROM orders o
JOIN order_products_train opt
ON o.order_id = opt.order_id
GROUP BY o.order_id,o.order_dow
) t
GROUP BY order_dow;

-- 19. Top 10 users with highest number of orders
SELECT
user_id,
MAX(order_number) AS total_orders
FROM orders
GROUP BY user_id
ORDER BY total_orders DESC
LIMIT 10;

-- 20. Products in each aisle and department
SELECT
d.department,
a.aisle,
COUNT(p.product_id) AS total_products
FROM products p
JOIN aisles a
ON p.aisle_id = a.aisle_id
JOIN departments d
ON p.department_id = d.department_id
GROUP BY d.department,a.aisle
ORDER BY total_products DESC;