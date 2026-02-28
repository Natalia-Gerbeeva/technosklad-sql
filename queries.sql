-- =========================================
-- SQL-запросы для анализа данных ТехноСклад
-- =========================================

-- 1. Общая сумма всех завершённых заказов
-- Цель: получить общую выручку по completed заказам
SELECT SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.status = 'completed';

-- 2. Клиенты, сделавшие более одного заказа
-- Цель: выявить клиентов с повторными покупками
SELECT
    c.first_name,
    c.last_name,
    COUNT(o.order_id) AS orders_count
FROM customers c
JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(o.order_id) > 1;

-- 3. Товары с остатком меньше 5
-- Цель: выявить низкие остатки
SELECT product_name, stock_quantity
FROM products
WHERE stock_quantity < 5;

-- 4. Самый популярный товар по количеству проданных единиц
-- Цель: найти товар-лидер по суммарному количеству проданных единиц
SELECT
    p.product_name,
    SUM(oi.quantity) AS total_sold
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.product_id, p.product_name
ORDER BY total_sold DESC
LIMIT 1;

-- 5. Клиенты, зарегистрировавшиеся за последний месяц
-- Цель: определить новых клиентов для анализа динамики привлечения.
SELECT
    first_name,
    last_name,
    email,
    registration_date
FROM customers
WHERE registration_date >= DATE_SUB(CURDATE(), INTERVAL 1 MONTH);

-- 6. Заказы с общей стоимостью свыше 10 000 рублей
-- Цель: найти крупные заказы (по сумме позиций quantity * unit_price)
SELECT
    o.order_id,
    SUM(oi.quantity * oi.unit_price) AS order_total
FROM orders o
JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_id
HAVING SUM(oi.quantity * oi.unit_price) > 10000;

-- 7. Категории товаров с наибольшей выручкой
-- Цель: определить, какие категории приносят больше всего дохода
SELECT
    p.category,
    SUM(oi.quantity * oi.unit_price) AS total_revenue
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id
GROUP BY p.category
ORDER BY total_revenue DESC;