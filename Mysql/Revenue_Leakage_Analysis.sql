CREATE database  revenue_leakage_analysis;
use  revenue_leakage_analysis;
SELECT database();

-- 1. Customers table
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    city VARCHAR(100),
    state VARCHAR(100),
    customer_segment VARCHAR(50),
    signup_date DATE
);

-- 2. Products table
CREATE TABLE products (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(150) NOT NULL,
    category VARCHAR(100),
    subcategory VARCHAR(100),
    brand VARCHAR(100),
    unit_cost DECIMAL(10,2) NOT NULL,
    selling_price DECIMAL(10,2) NOT NULL
);

-- 3. Discounts and promotions table
CREATE TABLE discounts_promos (
    promotion_id INT PRIMARY KEY,
    coupon_code VARCHAR(50) UNIQUE NOT NULL,
    discount_type VARCHAR(30),
    discount_percentage DECIMAL(5,2),
    start_date DATE,
    end_date DATE,
    stackable_flag BOOLEAN DEFAULT FALSE
);

-- 4. Orders table
CREATE TABLE orders (
    order_id INT PRIMARY KEY,
    order_date DATE NOT NULL,
    customer_id INT NOT NULL,
    payment_method VARCHAR(50),
    shipping_zone VARCHAR(50),
    order_status VARCHAR(30),
    shipping_cost DECIMAL(10,2) DEFAULT 0,

    FOREIGN KEY (customer_id)
        REFERENCES customers(customer_id)
);

-- 5. Order items table
CREATE TABLE order_items (
    order_item_id INT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    unit_cost_at_sale DECIMAL(10,2) NOT NULL,
    discount_amount DECIMAL(10,2) DEFAULT 0,
    coupon_code VARCHAR(50),

    FOREIGN KEY (order_id)
        REFERENCES orders(order_id),

    FOREIGN KEY (product_id)
        REFERENCES products(product_id),

    FOREIGN KEY (coupon_code)
        REFERENCES discounts_promos(coupon_code)
);

-- 6. Returns and logistics table
CREATE TABLE returns_logistics (
    return_id INT PRIMARY KEY,
    order_item_id INT NOT NULL,
    return_date DATE,
    return_reason VARCHAR(100),
    return_quantity INT NOT NULL,
    return_shipping_cost DECIMAL(10,2) DEFAULT 0,
    refurbishment_cost DECIMAL(10,2) DEFAULT 0,
    restocking_cost DECIMAL(10,2) DEFAULT 0,

    FOREIGN KEY (order_item_id)
        REFERENCES order_items(order_item_id)
);
SHOW TABLES;
DESCRIBE customers;
DESCRIBE products;
DESCRIBE discounts_promos;
DESCRIBE orders;
DESCRIBE order_items;
DESCRIBE returns_logistics;

USE revenue_leakage_analysis;
-- insert values in discounts promos table

INSERT INTO discounts_promos
(promotion_id, coupon_code, discount_type, discount_percentage,
 start_date, end_date, stackable_flag)
VALUES
(1, 'WELCOME10', 'Percentage', 18, '2024-08-29', '2024-12-14', 0),
(2, 'SAVE15', 'Percentage', 18, '2024-06-10', '2024-10-23', 1);
INSERT INTO discounts_promos
(promotion_id, coupon_code, discount_type, discount_percentage,
 start_date, end_date, stackable_flag)
VALUES
(3, 'FESTIVE20','Percentage',	25,	'2024-02-02',	'2024-07-14',	0),
(4,	'FLASH5',	'Percentage',	18,	'2025-04-21',	'2025-09-02',	0),
(5,	'LOYAL12'	,'Percentage'	,18	,'2025-05-05'	,'2025-09-18',	1),
(6	,'CLEARANCE25'	,'Fixed'	,15	,'2025-04-02',	'2025-07-20'	,0),
(7, 'APP10', 'Fixed', 20, '2024-03-21', '2024-05-26', 0),
(8, 'WEEKEND8', 'Percentage', 18, '2024-09-10', '2025-02-27', 0),
(9, 'MEGA18', 'Fixed', 5, '2024-05-15', '2024-08-24', 1),
(10, 'NEWUSER7', 'Percentage', 10, '2024-05-07', '2024-06-24', 0),
(11, 'DEAL22', 'Fixed', 5, '2024-09-26', '2025-02-14', 0),
(12, 'SPECIAL6', 'Percentage', 25, '2024-10-16', '2025-01-13', 0),
(13, 'BONUS14', 'Percentage', 7, '2024-06-07', '2024-09-30', 0),
(14, 'SHOPPING9', 'Percentage', 5, '2025-03-23', '2025-06-23', 0),
(15, 'FEST10', 'Percentage', 10, '2025-02-18', '2025-07-25', 1);

USE revenue_leakage_analysis;
-- to check table record counts  

SELECT 'customers' AS table_name, COUNT(*) AS total FROM customers
UNION ALL
SELECT 'products', COUNT(*) FROM products
UNION ALL
SELECT 'discounts_promos', COUNT(*) FROM discounts_promos
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'returns_logistics', COUNT(*) FROM returns_logistics;

USE revenue_leakage_analysis;

CREATE TABLE order_items_stage LIKE order_items;
USE revenue_leakage_analysis;

INSERT INTO order_items
(order_item_id, order_id, product_id, quantity,
 unit_price, unit_cost_at_sale, discount_amount, coupon_code)
SELECT
order_item_id, order_id, product_id, quantity,
unit_price, unit_cost_at_sale, discount_amount, coupon_code
FROM order_items_stage;

-- duplicate primary keys in each table

SELECT customer_id, COUNT(*)
FROM customers
GROUP BY customer_id
HAVING COUNT(*) > 1;

SELECT product_id, COUNT(*)
FROM products
GROUP BY product_id
HAVING COUNT(*) > 1;

SELECT order_id, COUNT(*)
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

SELECT order_item_id, COUNT(*)
FROM order_items
GROUP BY order_item_id
HAVING COUNT(*) > 1;


SELECT return_id, COUNT(*)
FROM returns_logistics
GROUP BY return_id
HAVING COUNT(*) > 1;

-- Check missing values (NULLs) in every table

SELECT
    SUM(customer_name IS NULL) AS missing_name,
    SUM(city IS NULL) AS missing_city,
    SUM(customer_segment IS NULL) AS missing_segment
FROM customers;

SELECT
    SUM(product_name IS NULL) AS missing_product_name,
    SUM(category IS NULL) AS missing_category,
    SUM(unit_cost IS NULL) AS missing_cost,
    SUM(selling_price IS NULL) AS missing_price
FROM products;
SELECT
    SUM(order_date IS NULL) AS missing_order_date,
    SUM(customer_id IS NULL) AS missing_customer_id,
    SUM(order_status IS NULL) AS missing_status
FROM orders;
-- to check invalid business value check selling price and cost 
SELECT *
FROM products
WHERE unit_cost < 0
   OR selling_price < 0;

-- to check whether anyone have products sell below cost:
SELECT
    product_id,
    product_name,
    unit_cost,
    selling_price,
    selling_price - unit_cost AS unit_margin
FROM products
WHERE selling_price < unit_cost;

-- checking order items specially there numerical tables quantity and financial values
SELECT *
FROM order_items
WHERE quantity <= 0
   OR unit_price < 0
   OR unit_cost_at_sale < 0
   OR discount_amount < 0;

-- Validate foreign key 
SELECT o.order_id
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
WHERE c.customer_id IS NULL;

-- Check if every order item belongs to a valid order:
SELECT oi.order_item_id
FROM order_items oi
LEFT JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_id IS NULL;

-- Check if every order item belongs to a valid product:
SELECT oi.order_item_id
FROM order_items oi
LEFT JOIN products p
    ON oi.product_id = p.product_id
WHERE p.product_id IS NULL;

-- Check invalid return from quantities and costs:
SELECT *
FROM returns_logistics
WHERE return_quantity <= 0
   OR return_shipping_cost < 0
   OR refurbishment_cost < 0
   OR restocking_cost < 0;


-- Check whether return quantities exceed purchased quantities:
SELECT
    oi.order_item_id,
    oi.quantity AS purchased_quantity,
    SUM(r.return_quantity) AS total_returned_quantity
FROM order_items oi
JOIN returns_logistics r
    ON oi.order_item_id = r.order_item_id
GROUP BY
    oi.order_item_id,
    oi.quantity
HAVING SUM(r.return_quantity) > oi.quantity;

-- Calculate Business KPI 
/*
gross revenue = quantity * unit price 
Net Revenue = Gross Revenue − Discount Amount
*/
SELECT
    ROUND(SUM(quantity * unit_price), 2) AS gross_revenue,
    ROUND(SUM(discount_amount), 2) AS total_discounts,
    ROUND(SUM(quantity * unit_price - discount_amount), 2) AS net_revenue
FROM order_items;
-- gross_revenue = 976432.66 , total_discounys = 110567.91, net_reveune = 865864.75

-- product cost of quantities sold  
SELECT
    ROUND(SUM(quantity * unit_cost_at_sale), 2) AS total_cogs 
FROM order_items;

-- total_cogs(cost of goodds sold) = 633768.78
/* 
Gross Profit = Net Revenue − total_cogs
Gross Margin % = Gross Profit ÷ Net Revenue × 100
*/
SELECT
    ROUND(SUM(quantity * unit_price - discount_amount), 2) AS net_revenue,
    ROUND(SUM(quantity * unit_cost_at_sale), 2) AS total_cogs,
    ROUND(
        SUM(quantity * unit_price - discount_amount)
        - SUM(quantity * unit_cost_at_sale),
        2
    ) AS gross_profit,
    ROUND(
        (
            SUM(quantity * unit_price - discount_amount)
            - SUM(quantity * unit_cost_at_sale)
        )
        / NULLIF(SUM(quantity * unit_price - discount_amount), 0)
        * 100,
        2
    ) AS gross_margin_percentage
FROM order_items; 

-- gross_profit = 232095.97 and gross_margin_percent = 26.81 

-- calculate the total purchased quantity and returned quantity.
SELECT
    SUM(oi.quantity) AS total_quantity_sold,
    SUM(r.return_quantity) AS total_quantity_returned,

    ROUND(
        SUM(r.return_quantity) /
        NULLIF(SUM(oi.quantity), 0) * 100,
        2
    ) AS return_rate_percentage

FROM order_items oi
LEFT JOIN returns_logistics r
    ON oi.order_item_id = r.order_item_id;
    
/*  total_quantity_sold = 5299 , total_quantity_returned = 454 , return_rate_percent = 8.57
*/

-- Shipping cost is stored at the orders level. We should not join it directly to order_items for summing, because each order may contain multiple items.
SELECT
    ROUND(SUM(shipping_cost), 2) AS total_forward_shipping_cost
FROM orders; -- total_forward_shipping_cost = 160128.25


-- Total Return Logistics Cost:- This includes return shipping, refurbishment, and restocking costs.

SELECT
    ROUND(SUM(return_shipping_cost), 2) AS return_shipping_cost,

    ROUND(SUM(refurbishment_cost), 2) AS refurbishment_cost,

    ROUND(SUM(restocking_cost), 2) AS restocking_cost,

    ROUND(
        SUM(return_shipping_cost
            + refurbishment_cost
            + restocking_cost),
        2
    ) AS total_return_logistics_cost

FROM returns_logistics;
-- return_shipping cost = 37577 , refurbishment cost = 41226.81 , restocking cost = 18273.97, total_return logistics cost = 97077.78

/* Contribution Profit After Logistics :- profit remaining after product costs and logistics expenses.
Contribution Profit  = Net Revenue - COGS - Forward Shipping - Return Logistics Cost*/

SELECT
    kpi.net_revenue,
    kpi.total_cogs,
    ship.forward_shipping_cost,
    ret.total_return_logistics_cost,

    ROUND(
        kpi.net_revenue
        - kpi.total_cogs
        - ship.forward_shipping_cost
        - ret.total_return_logistics_cost,
        2
    ) AS contribution_profit

FROM
(
    SELECT
        SUM(quantity * unit_price - discount_amount) AS net_revenue,
        SUM(quantity * unit_cost_at_sale) AS total_cogs
    FROM order_items
) kpi

CROSS JOIN
(
    SELECT SUM(shipping_cost) AS forward_shipping_cost
    FROM orders
) ship

CROSS JOIN
(
    SELECT SUM(
        return_shipping_cost
        + refurbishment_cost
        + restocking_cost
    ) AS total_return_logistics_cost
    FROM returns_logistics
) ret;

-- net_revenue = 865864.75, cogs = 633768.78, forward shipping = 160128.25, total return cost = 97077.78, contribution profit = -25110.06


-- we need to see the order statuses and decide whether cancelled orders should be excluded.

SELECT
    order_status,
    COUNT(*) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;
-- delivered = 1798, cancelled = 102, processing = 100 orders

-- all calculation only for delivered orders only 
-- Delivered Gross Revenue, Net Revenue, COGS, and Profit

SELECT
    ROUND(SUM(oi.quantity * oi.unit_price), 2) AS gross_revenue,

    ROUND(SUM(oi.discount_amount), 2) AS total_discounts,

    ROUND(
        SUM(oi.quantity * oi.unit_price - oi.discount_amount),
        2
    ) AS net_revenue,

    ROUND(SUM(oi.quantity * oi.unit_cost_at_sale), 2) AS total_cogs,

    ROUND(
        SUM(oi.quantity * oi.unit_price - oi.discount_amount)
        - SUM(oi.quantity * oi.unit_cost_at_sale),
        2
    ) AS gross_profit

FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'Delivered';
-- gross revenue = 870772.04, total discount = 99275.50, net revenue = 771496.54, cogs = 565348.26, gross profit = 206148.28


-- Delivered Forward Shipping Cost
SELECT
    ROUND(SUM(shipping_cost), 2) AS delivered_shipping_cost
FROM orders
WHERE order_status = 'Delivered'; -- delivered shipping cost = 143886.02

-- Delivered Return Logistics Costs

SELECT
    ROUND(SUM(r.return_shipping_cost), 2) AS return_shipping_cost,

    ROUND(SUM(r.refurbishment_cost), 2) AS refurbishment_cost,

    ROUND(SUM(r.restocking_cost), 2) AS restocking_cost,

    ROUND(
        SUM(
            r.return_shipping_cost
            + r.refurbishment_cost
            + r.restocking_cost
        ),
        2
    ) AS total_return_logistics_cost

FROM returns_logistics r
JOIN order_items oi
    ON r.order_item_id = oi.order_item_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'Delivered';
-- return shipping cost= 37577, refurbishment cost = 41226.81, restocking cost = 18273.97, total return cost = 97077.78

-- Delivered Return Rate
SELECT
    sold.total_quantity_sold,
    returned.total_quantity_returned,

    ROUND(
        returned.total_quantity_returned
        / NULLIF(sold.total_quantity_sold, 0) * 100,
        2
    ) AS return_rate_percentage

FROM
(
    SELECT SUM(oi.quantity) AS total_quantity_sold
    FROM order_items oi
    JOIN orders o
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'Delivered'
) sold

CROSS JOIN
(
    SELECT SUM(r.return_quantity) AS total_quantity_returned
    FROM returns_logistics r
    JOIN order_items oi
        ON r.order_item_id = oi.order_item_id
    JOIN orders o
        ON oi.order_id = o.order_id
    WHERE o.order_status = 'Delivered'
) returned;
-- total quantity sold = 4724, total quantity return = 454, return rate % = 9.61


-- Identify which product category generate most and least profit
USE revenue_leakage_analysis;

SELECT
    p.category,
    SUM(oi.quantity * oi.unit_price) AS gross_revenue,
    SUM(oi.discount_amount) AS total_discount,
    SUM(oi.quantity * oi.unit_price - oi.discount_amount) AS net_revenue,
    SUM(oi.quantity * oi.unit_cost_at_sale) AS total_cost,
    SUM(
        oi.quantity * oi.unit_price
        - oi.discount_amount
        - oi.quantity * oi.unit_cost_at_sale
    ) AS gross_profit,
    ROUND(
        SUM(
            oi.quantity * oi.unit_price
            - oi.discount_amount
            - oi.quantity * oi.unit_cost_at_sale
        )
        /
        NULLIF(
            SUM(oi.quantity * oi.unit_price - oi.discount_amount),
            0
        ) * 100,
        2
    ) AS profit_margin_percentage
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
JOIN products p
    ON oi.product_id = p.product_id
WHERE o.order_status = 'Delivered'
GROUP BY p.category
ORDER BY gross_profit ASC;

-- home and kitchen :- profit margin is 25.67 , electronics:- 26.33, sports:- 27.28, beauty:- 25.03, fashion:- 29.27 
-- but gross profit :- home and kitchen have least :- 36782.45 and most fashion:- 46800

-- identify which products are receiving the highest discounts and how those discounts affect profit.
/*
find top 10 products receiving the highest total discounts
- Sales quantity of each product */

SELECT
    p.product_id,
    p.product_name,
    p.category,
    SUM(oi.quantity) AS total_quantity_sold,
    SUM(oi.quantity * oi.unit_price) AS gross_revenue,
    SUM(oi.discount_amount) AS total_discount,
    ROUND(
        SUM(oi.discount_amount) /
        NULLIF(SUM(oi.quantity * oi.unit_price), 0) * 100,
        2
    ) AS discount_percentage,
    SUM(
        oi.quantity * oi.unit_price
        - oi.discount_amount
        - oi.quantity * oi.unit_cost_at_sale
    ) AS gross_profit
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
JOIN products p
    ON oi.product_id = p.product_id
WHERE o.order_status = 'Delivered'
GROUP BY
    p.product_id,
    p.product_name,
    p.category
ORDER BY total_discount DESC
LIMIT 10;

-- identify the products that generate negative gross profit after discounts and product costs.

SELECT
    p.product_id,
    p.product_name,
    p.category,
    SUM(oi.quantity) AS total_quantity_sold,
    SUM(oi.quantity * oi.unit_price) AS gross_revenue,
    SUM(oi.discount_amount) AS total_discount,
    SUM(oi.quantity * oi.unit_cost_at_sale) AS total_cost,
    SUM(
        oi.quantity * oi.unit_price
        - oi.discount_amount
        - oi.quantity * oi.unit_cost_at_sale
    ) AS gross_profit,
    ROUND(
        SUM(
            oi.quantity * oi.unit_price
            - oi.discount_amount
            - oi.quantity * oi.unit_cost_at_sale
        )
        /
        NULLIF(
            SUM(oi.quantity * oi.unit_price - oi.discount_amount),
            0
        ) * 100,
        2
    ) AS profit_margin_percentage
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
JOIN products p
    ON oi.product_id = p.product_id
WHERE o.order_status = 'Delivered'
GROUP BY
    p.product_id,
    p.product_name,
    p.category
HAVING gross_profit < 0
ORDER BY gross_profit ASC;

/*
find - Products generating negative profit
- Discount impact on profitability
*/

-- identify which return reasons are causing the highest operational costs.

SELECT
    rl.return_reason,
    COUNT(rl.return_id) AS total_returns,
    SUM(rl.return_quantity) AS total_returned_quantity,
    SUM(rl.return_shipping_cost) AS return_shipping_cost,
    SUM(rl.refurbishment_cost) AS refurbishment_cost,
    SUM(rl.restocking_cost) AS restocking_cost,
    SUM(
        rl.return_shipping_cost
        + rl.refurbishment_cost
        + rl.restocking_cost
    ) AS total_return_logistics_cost
FROM returns_logistics rl
JOIN order_items oi
    ON rl.order_item_id = oi.order_item_id
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'Delivered'
GROUP BY rl.return_reason
ORDER BY total_return_logistics_cost DESC;

-- identify which coupons are generating revenue and which may be reducing profitability through excessive discounts.

SELECT
    oi.coupon_code,
    COUNT(DISTINCT oi.order_id) AS total_orders,
    SUM(oi.quantity) AS total_quantity_sold,
    SUM(oi.quantity * oi.unit_price) AS gross_revenue,
    SUM(oi.discount_amount) AS total_discount,
    SUM(
        oi.quantity * oi.unit_price
        - oi.discount_amount
        - oi.quantity * oi.unit_cost_at_sale
    ) AS gross_profit,
    ROUND(
        SUM(oi.discount_amount) /
        NULLIF(SUM(oi.quantity * oi.unit_price), 0) * 100,
        2
    ) AS discount_percentage
FROM order_items oi
JOIN orders o
    ON oi.order_id = o.order_id
WHERE o.order_status = 'Delivered'
  AND oi.coupon_code IS NOT NULL
GROUP BY oi.coupon_code
ORDER BY gross_profit ASC;

-- identify which customer segments generate the highest revenue and profit.

SELECT
    c.customer_segment,
    COUNT(DISTINCT o.customer_id) AS total_customers,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.quantity) AS total_quantity_sold,
    SUM(oi.quantity * oi.unit_price) AS gross_revenue,
    SUM(oi.discount_amount) AS total_discount,
    SUM(
        oi.quantity * oi.unit_price - oi.discount_amount
    ) AS net_revenue,
    SUM(
        oi.quantity * oi.unit_cost_at_sale
    ) AS total_cost,
    SUM(
        oi.quantity * oi.unit_price
        - oi.discount_amount
        - oi.quantity * oi.unit_cost_at_sale
    ) AS gross_profit
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'Delivered'
GROUP BY c.customer_segment
ORDER BY gross_profit DESC;

-- identify the top 10 customers who generate the highest gross profit for the business.

SELECT
    c.customer_id,
    c.customer_name,
    c.customer_segment,
    c.city,
    c.state,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.quantity) AS total_quantity,
    SUM(
        oi.quantity * oi.unit_price - oi.discount_amount
    ) AS net_revenue,
    SUM(
        oi.quantity * oi.unit_cost_at_sale
    ) AS total_cost,
    SUM(
        oi.quantity * oi.unit_price
        - oi.discount_amount
        - oi.quantity * oi.unit_cost_at_sale
    ) AS gross_profit
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'Delivered'
GROUP BY
    c.customer_id,
    c.customer_name,
    c.customer_segment,
    c.city,
    c.state
ORDER BY gross_profit DESC
LIMIT 10;

-- estimate customer value based on their total delivered-order revenue and profit.

SELECT
    c.customer_id,
    c.customer_name,
    c.customer_segment,
    c.signup_date,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(
        oi.quantity * oi.unit_price - oi.discount_amount
    ) AS lifetime_revenue,
    SUM(
        oi.quantity * oi.unit_cost_at_sale
    ) AS lifetime_cost,
    SUM(
        oi.quantity * oi.unit_price
        - oi.discount_amount
        - oi.quantity * oi.unit_cost_at_sale
    ) AS lifetime_gross_profit,
    ROUND(
        SUM(
            oi.quantity * oi.unit_price
            - oi.discount_amount
            - oi.quantity * oi.unit_cost_at_sale
        ) / NULLIF(COUNT(DISTINCT o.order_id), 0),
        2
    ) AS average_profit_per_order
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'Delivered'
GROUP BY
    c.customer_id,
    c.customer_name,
    c.customer_segment,
    c.signup_date
ORDER BY lifetime_gross_profit DESC;

-- categorize customers based on how frequently they purchase.
SELECT
    c.customer_id,
    c.customer_name,
    c.customer_segment,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(
        oi.quantity * oi.unit_price
        - oi.discount_amount
    ) AS net_revenue,
    CASE
        WHEN COUNT(DISTINCT o.order_id) >= 5
            THEN 'Frequent Customer'
        WHEN COUNT(DISTINCT o.order_id) BETWEEN 2 AND 4
            THEN 'Repeat Customer'
        ELSE 'One-Time Customer'
    END AS purchase_frequency_segment
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'Delivered'
GROUP BY
    c.customer_id,
    c.customer_name,
    c.customer_segment
ORDER BY total_orders DESC;

-- calculate how much revenue each customer contributes to the business and their percentage of total revenue.
WITH customer_revenue AS (
    SELECT
        c.customer_id,
        c.customer_name,
        c.customer_segment,
        SUM(
            oi.quantity * oi.unit_price
            - oi.discount_amount
        ) AS net_revenue
    FROM customers c
    JOIN orders o
        ON c.customer_id = o.customer_id
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'Delivered'
    GROUP BY
        c.customer_id,
        c.customer_name,
        c.customer_segment
)
SELECT
    customer_id,
    customer_name,
    customer_segment,
    net_revenue,
    ROUND(
        net_revenue /
        NULLIF(SUM(net_revenue) OVER (), 0) * 100,
        2
    ) AS revenue_contribution_percentage
FROM customer_revenue
ORDER BY net_revenue DESC;

-- compare the profitability of each customer segment. 
-- This helps to identify which segment generates the highest profit margin, not just the highest revenue.

SELECT
    c.customer_segment,
    SUM(
        oi.quantity * oi.unit_price - oi.discount_amount
    ) AS net_revenue,
    SUM(
        oi.quantity * oi.unit_cost_at_sale
    ) AS total_cost,
    SUM(
        oi.quantity * oi.unit_price
        - oi.discount_amount
        - oi.quantity * oi.unit_cost_at_sale
    ) AS gross_profit,
    ROUND(
        SUM(
            oi.quantity * oi.unit_price
            - oi.discount_amount
            - oi.quantity * oi.unit_cost_at_sale
        )
        /
        NULLIF(
            SUM(oi.quantity * oi.unit_price - oi.discount_amount),
            0
        ) * 100,
        2
    ) AS profit_margin_percentage
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'Delivered'
GROUP BY c.customer_segment
ORDER BY profit_margin_percentage DESC;

-- summary of each customer segment, including customers, orders, revenue, discounts, and profit.

SELECT
    c.customer_segment,
    COUNT(DISTINCT c.customer_id) AS total_customers,
    COUNT(DISTINCT o.order_id) AS total_orders,
    SUM(oi.quantity) AS total_quantity_sold,
    SUM(oi.quantity * oi.unit_price) AS gross_revenue,
    SUM(oi.discount_amount) AS total_discount,
    SUM(
        oi.quantity * oi.unit_price - oi.discount_amount
    ) AS net_revenue,
    SUM(
        oi.quantity * oi.unit_cost_at_sale
    ) AS total_cost,
    SUM(
        oi.quantity * oi.unit_price
        - oi.discount_amount
        - oi.quantity * oi.unit_cost_at_sale
    ) AS gross_profit,
    ROUND(
        SUM(
            oi.quantity * oi.unit_price
            - oi.discount_amount
            - oi.quantity * oi.unit_cost_at_sale
        )
        /
        NULLIF(
            SUM(oi.quantity * oi.unit_price - oi.discount_amount),
            0
        ) * 100,
        2
    ) AS profit_margin_percentage
FROM customers c
JOIN orders o
    ON c.customer_id = o.customer_id
JOIN order_items oi
    ON o.order_id = oi.order_id
WHERE o.order_status = 'Delivered'
GROUP BY c.customer_segment
ORDER BY gross_profit DESC;

-- identofy how much revenue and profit change per month :- why which we can find out high performing month and low performing month

WITH monthly_sales AS (
    SELECT
        DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,

        SUM(oi.quantity * oi.unit_price) AS gross_revenue,

        SUM(oi.discount_amount) AS total_discount,

        SUM(
            oi.quantity * oi.unit_price
            - oi.discount_amount
        ) AS net_revenue,

        SUM(
            oi.quantity * oi.unit_cost_at_sale
        ) AS total_cost,

        SUM(
            oi.quantity * oi.unit_price
            - oi.discount_amount
            - oi.quantity * oi.unit_cost_at_sale
        ) AS gross_profit

    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id

    WHERE o.order_status = 'Delivered'

    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
)

SELECT
    sales_month,
    gross_revenue,
    total_discount,
    net_revenue,
    total_cost,
    gross_profit,

    ROUND(
        gross_profit / NULLIF(net_revenue, 0) * 100,
        2
    ) AS profit_margin_percentage

FROM monthly_sales
ORDER BY sales_month;

-- calculate how much net revenue increases or decreases compared with the previous month using the LAG() window function.

WITH monthly_revenue AS (
    SELECT
        DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
        SUM(
            oi.quantity * oi.unit_price
            - oi.discount_amount
        ) AS net_revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'Delivered'
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
),

revenue_comparison AS (
    SELECT
        sales_month,
        net_revenue,

        LAG(net_revenue) OVER (
            ORDER BY sales_month
        ) AS previous_month_revenue

    FROM monthly_revenue
)

SELECT
    sales_month,
    net_revenue,
    previous_month_revenue,

    ROUND(
        net_revenue - previous_month_revenue,
        2
    ) AS revenue_change,

    ROUND(
        (net_revenue - previous_month_revenue)
        / NULLIF(previous_month_revenue, 0) * 100,
        2
    ) AS mom_growth_percentage

FROM revenue_comparison
ORDER BY sales_month;
/*
mom_growth -- null :- no previous month data 
mom_growth -- +ve :- revenue increased
mom_growth -- -ve :- revenue descreased as compare to previous month 
*/

-- top 5 rank products within each month based on their net revenue. 
-- This identifies the best-performing products month by month.

WITH monthly_product_revenue AS (
    SELECT
        DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
        p.product_id,
        p.product_name,
        p.category,

        SUM(
            oi.quantity * oi.unit_price
            - oi.discount_amount
        ) AS net_revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    WHERE o.order_status = 'Delivered'
    GROUP BY
        DATE_FORMAT(o.order_date, '%Y-%m'),
        p.product_id,
        p.product_name,
        p.category
),
product_ranking AS (
    SELECT
        sales_month,
        product_id,
        product_name,
        category,
        net_revenue,
        RANK() OVER (
            PARTITION BY sales_month
            ORDER BY net_revenue DESC
        ) AS revenue_rank
    FROM monthly_product_revenue
)
SELECT
    sales_month,
    product_id,
    product_name,
    category,
    net_revenue,
    revenue_rank
FROM product_ranking
WHERE revenue_rank <= 5
ORDER BY sales_month, revenue_rank;

-- calculate cumulative net revenue over time using the SUM() window function.
-- This shows how revenue accumulates month by month.

WITH monthly_revenue AS (
    SELECT
        DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
        SUM(
            oi.quantity * oi.unit_price - oi.discount_amount
        ) AS net_revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    WHERE o.order_status = 'Delivered'
    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
)
SELECT
    sales_month,
    net_revenue,
    SUM(net_revenue) OVER (
        ORDER BY sales_month
        ROWS BETWEEN UNBOUNDED PRECEDING
        AND CURRENT ROW
    ) AS cumulative_revenue
FROM monthly_revenue
ORDER BY sales_month;

-- identify which products contribute the most to total revenue and how much of the overall revenue comes from the top products.

WITH product_revenue AS (
    SELECT
        p.product_id,
        p.product_name,
        p.category,
        SUM(
            oi.quantity * oi.unit_price
            - oi.discount_amount
        ) AS net_revenue
    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id
    JOIN products p
        ON oi.product_id = p.product_id
    WHERE o.order_status = 'Delivered'
    GROUP BY
        p.product_id,
        p.product_name,
        p.category
),
revenue_contribution AS (
    SELECT
        product_id,
        product_name,
        category,
        net_revenue,

        ROUND(
            net_revenue /
            NULLIF(SUM(net_revenue) OVER (), 0) * 100,
            2
        ) AS revenue_percentage,

        SUM(net_revenue) OVER (
            ORDER BY net_revenue DESC
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS cumulative_revenue
    FROM product_revenue
)

SELECT
    product_id,
    product_name,
    category,
    net_revenue,
    revenue_percentage,
    ROUND(
        cumulative_revenue /
        NULLIF(SUM(net_revenue) OVER (), 0) * 100,
        2
    ) AS cumulative_revenue_percentage
FROM revenue_contribution
ORDER BY net_revenue DESC;

-- combine monthly revenue, monthly profit, profit margin, and month-over-month growth into one summary.

WITH monthly_summary AS (
    SELECT
        DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,

        SUM(
            oi.quantity * oi.unit_price
            - oi.discount_amount
        ) AS net_revenue,

        SUM(
            oi.quantity * oi.unit_cost_at_sale
        ) AS total_cost,

        SUM(
            oi.quantity * oi.unit_price
            - oi.discount_amount
            - oi.quantity * oi.unit_cost_at_sale
        ) AS gross_profit

    FROM orders o
    JOIN order_items oi
        ON o.order_id = oi.order_id

    WHERE o.order_status = 'Delivered'

    GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
),

monthly_growth AS (
    SELECT
        sales_month,
        net_revenue,
        total_cost,
        gross_profit,
        LAG(net_revenue) OVER (
            ORDER BY sales_month
        ) AS previous_month_revenue

    FROM monthly_summary
)
SELECT
    sales_month,
    net_revenue,
    total_cost,
    gross_profit,

    ROUND(
        gross_profit /
        NULLIF(net_revenue, 0) * 100,
        2
    ) AS profit_margin_percentage,

    ROUND(
        (net_revenue - previous_month_revenue) /
        NULLIF(previous_month_revenue, 0) * 100,
        2
    ) AS mom_growth_percentage
FROM monthly_growth
ORDER BY sales_month;
