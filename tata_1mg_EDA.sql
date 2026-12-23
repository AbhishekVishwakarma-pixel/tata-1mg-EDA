USE tata1mg_db;

-- ============================================================
-- PROJECT: TATA 1MG BUSINESS DATA ANALYSIS
-- DATABASE: MySQL
-- PURPOSE: Analyse sales, customers, delivery, products and
--          healthcare operations.
-- ============================================================


-- ============================================================
-- SECTION 1: BUSINESS & SALES ANALYSIS
-- ============================================================

-- Q1. Total orders, delivered orders, revenue and AOV
--     for October 2026.

-- Total orders
SELECT COUNT(*) AS total_orders
FROM orders
WHERE order_datetime >= '2026-10-01'
  AND order_datetime < '2026-11-01';

-- Delivered orders
SELECT COUNT(*) AS delivered_orders
FROM orders
WHERE order_status = 'Delivered'
  AND order_datetime >= '2026-10-01'
  AND order_datetime < '2026-11-01';

-- Revenue from delivered orders
SELECT SUM(order_value) AS revenue
FROM orders
WHERE order_status = 'Delivered'
  AND order_datetime >= '2026-10-01'
  AND order_datetime < '2026-11-01';

-- Average Order Value (AOV)
SELECT ROUND(
    SUM(order_value) / COUNT(order_id), 2
) AS AOV
FROM orders
WHERE order_status = 'Delivered'
  AND order_datetime >= '2026-10-01'
  AND order_datetime < '2026-11-01';


-- Q2. Top 10 cities by order volume and percentage share.

SELECT
    L.city_name,
    COUNT(O.order_id) AS orders_per_city,
    CONCAT(
        ROUND(
            COUNT(O.order_id) /
            SUM(COUNT(O.order_id)) OVER () * 100,
            2
        ),
        '%'
    ) AS percentage_share
FROM orders AS O
LEFT JOIN customers AS C
    ON O.customer_id = C.customer_id
LEFT JOIN cities AS L
    ON C.city_id = L.city_id
GROUP BY L.city_name
ORDER BY orders_per_city DESC
LIMIT 10;


-- Q3. Compare Fever & Cold sales in September–October
--     2026 vs September–October 2025 by region.
--     Calculate Year-over-Year growth.

WITH sales_analysis AS (
    SELECT L.region,P.category,
        COUNT(DISTINCT O.order_id) AS total_orders,
        SUM(
            CASE
                WHEN YEAR(O.order_datetime) = 2026
                THEN OT.quantity * OT.unit_price
                ELSE 0
            END
        ) AS total_sales_2026,
        SUM(
            CASE
                WHEN YEAR(O.order_datetime) = 2025
                THEN OT.quantity * OT.unit_price
                ELSE 0
            END
        ) AS total_sales_2025

    FROM orders AS O
    JOIN order_items AS OT
        USING (order_id)
    JOIN products AS P
        USING (product_id)
    JOIN customers AS CU
        USING (customer_id)
    JOIN cities AS L
        USING (city_id)

    WHERE MONTH(O.order_datetime) IN (9, 10)
      AND YEAR(O.order_datetime) IN (2025, 2026)
      AND OT.item_status = 'Fulfilled'
      AND P.category = 'Fever & Cold'

    GROUP BY L.region, P.category
)

SELECT
    *,
    ROUND(
        (total_sales_2026 - total_sales_2025)
        * 100.0 / NULLIF(total_sales_2025, 0),
        2
    ) AS yoy_growth_percentage
FROM sales_analysis
ORDER BY yoy_growth_percentage DESC;


-- ============================================================
-- SECTION 2: DELIVERY & OPERATIONS ANALYSIS
-- ============================================================

-- Q4. Percentage of Express orders delivered after 60 minutes
--     by city.

WITH express_delivery AS (
    SELECT
        C.city_name,
        TIMESTAMPDIFF(
            MINUTE,
            O.order_datetime,
            O.delivered_datetime
        ) AS minutes_taken
    FROM cities AS C
    JOIN customers AS CU
        USING (city_id)
    JOIN orders AS O
        USING (customer_id)
    WHERE O.delivery_type = 'Express'
)

SELECT
    city_name,
    COUNT(minutes_taken) AS express_orders,
    ROUND(
        SUM(minutes_taken > 60)
        * 100.0 / COUNT(minutes_taken),
        2
    ) AS percentage_late_orders
FROM express_delivery
GROUP BY city_name
ORDER BY percentage_late_orders DESC;


-- Q5. Which hour of the day has the highest average
--     Express delivery time in Pune?

SELECT
    C.city_name,
    COUNT(DISTINCT O.order_id) AS total_orders,
    HOUR(O.order_datetime) AS ordering_hour,

    AVG(
        TIMESTAMPDIFF(
            MINUTE,
            O.order_datetime,
            O.delivered_datetime
        )
    ) AS average_delivery_duration

FROM orders AS O
JOIN customers AS CU
    USING (customer_id)
JOIN cities AS C
    USING (city_id)

WHERE O.delivery_type = 'Express'
  AND O.order_status IN ('Delivered', 'Returned')
  AND C.city_name = 'Pune'

GROUP BY C.city_name, ordering_hour
ORDER BY average_delivery_duration DESC;


-- Q6. Are COD orders cancelled more often than UPI or
--     Card orders?

SELECT
    payment_mode,
    COUNT(order_status) AS total_orders,

    ROUND(
        SUM(
            CASE
                WHEN order_status = 'Cancelled' THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(order_status),
        2
    ) AS cancellation_rate

FROM orders
GROUP BY payment_mode
ORDER BY cancellation_rate DESC;


-- ============================================================
-- SECTION 3: CUSTOMER ANALYSIS
-- ============================================================

-- Q7. Which acquisition channel brings customers with
--     the highest Average Order Value?

SELECT
    C.acquisition_channel,
    ROUND(
        SUM(O.order_value) / COUNT(O.order_id),
        2
    ) AS AOV

FROM orders AS O
JOIN customers AS C
    USING (customer_id)

GROUP BY C.acquisition_channel
ORDER BY AOV DESC;


-- Q8. Find customers who bought Diabetes medicines
--     in 3 or more distinct orders but placed no orders
--     in October 2026.

SELECT
    C.customer_id,
    C.customer_name,
    COUNT(DISTINCT OT.order_id) AS total_diabetes_orders

FROM orders AS O
JOIN customers AS C
    USING (customer_id)
JOIN order_items AS OT
    USING (order_id)
JOIN products AS P
    USING (product_id)
WHERE P.category = 'Diabetes'
AND NOT EXISTS (
    SELECT 1
    FROM orders AS O2
    WHERE O2.customer_id = C.customer_id
      AND O2.order_datetime >= '2026-10-01'
      AND O2.order_datetime < '2026-11-01'
)

GROUP BY C.customer_id, C.customer_name

HAVING COUNT(DISTINCT OT.order_id) >= 3;


-- ============================================================
-- SECTION 4: PRODUCT ANALYSIS
-- ============================================================

-- Q9. Analyse Fever & Cold products marked Out of Stock
--     during September–October 2026.
--     Find affected orders and units lost by city.

SELECT
    C.city_name,
    P.category,
    P.product_id,
    P.product_name,
    OT.item_status,

    COUNT(DISTINCT O.order_id) AS orders_affected,
    SUM(OT.quantity) AS total_units_lost

FROM order_items AS OT
JOIN orders AS O
    USING (order_id)
JOIN products AS P
    USING (product_id)
JOIN customers AS CU
    USING (customer_id)
JOIN cities AS C
    USING (city_id)

WHERE P.category = 'Fever & Cold'
  AND OT.item_status = 'Out of Stock'
  AND O.order_datetime >= '2026-09-01'
  AND O.order_datetime < '2026-11-01'

GROUP BY
    C.city_name,
    P.category,
    P.product_id,
    P.product_name,
    OT.item_status;


-- Q10. By category, find items switched to a cheaper generic,
--      percentage switched and total customer savings.

SELECT
    P.category,

    SUM(
        CASE
            WHEN OT.substituted_from_product_id IS NOT NULL
            THEN OT.quantity
            ELSE 0
        END
    ) AS items_switched,

    ROUND(
        SUM(
            CASE
                WHEN OT.substituted_from_product_id IS NOT NULL
                THEN OT.quantity
                ELSE 0
            END
        ) * 100.0 / NULLIF(SUM(OT.quantity), 0),
        2
    ) AS percentage_switched,

    SUM(
        CASE
            WHEN OT.substituted_from_product_id IS NOT NULL
            THEN (P.selling_price - P2.selling_price) * OT.quantity
            ELSE 0
        END
    ) AS total_customer_savings

FROM products AS P
JOIN order_items AS OT
    USING (product_id)
LEFT JOIN products AS P2
    ON OT.substituted_from_product_id = P2.product_id

GROUP BY P.category;


-- ============================================================
-- SECTION 5: LABORATORY & HEALTHCARE OPERATIONS
-- ============================================================

-- Q11. Count Fever Panel test bookings per city per week
--      since August 2026.
--      Flag weeks with more than 50% growth over the previous week.

WITH test_analysis AS (
    SELECT
        C.city_name,
        LT.test_category,
        WEEK(LB.booking_datetime) AS booking_week,

        COUNT(LB.booking_id) AS total_orders,

        LAG(COUNT(LB.booking_id)) OVER (
            PARTITION BY C.city_name
            ORDER BY WEEK(LB.booking_datetime)
        ) AS previous_week_orders

    FROM cities AS C
    JOIN customers AS CU
        USING (city_id)
    JOIN lab_bookings AS LB
        USING (customer_id)
    JOIN lab_tests AS LT
        USING (test_id)

    WHERE LB.collection_status = 'Collected'
      AND LT.test_category = 'Fever Panel'
      AND LB.booking_datetime >= '2026-08-01'

    GROUP BY
        C.city_name,
        LT.test_category,
        WEEK(LB.booking_datetime)
)

SELECT
    *,
    CASE
        WHEN previous_week_orders IS NOT NULL
         AND previous_week_orders > 0
         AND (
             (total_orders - previous_week_orders)
             * 100.0 / previous_week_orders
         ) > 50
        THEN 'YES'
        ELSE 'NO'
    END AS growth_flag

FROM test_analysis
ORDER BY city_name, booking_week;


-- Q12. Which lab tests have the highest share of
--      Missed or Rescheduled collections?

SELECT
    LT.test_name,

    ROUND(
        SUM(
            CASE
                WHEN LB.collection_status IN ('Missed', 'Rescheduled')
                THEN 1
                ELSE 0
            END
        ) * 100.0 / COUNT(LB.collection_status),
        2
    ) AS percentage_share

FROM lab_tests AS LT
JOIN lab_bookings AS LB
    USING (test_id)

GROUP BY LT.test_name
ORDER BY percentage_share DESC;


-- Q13. Rank phlebotomists within each city by completed
--      collections. Return ranks 1 to 3, including ties.

WITH phlebotomist_analysis AS (
    SELECT
        P.phlebotomist_id,
        P.phlebotomist_name,
        C.city_name,

        COUNT(LB.collection_status) AS total_samples_collected

    FROM phlebotomists AS P
    JOIN cities AS C
        USING (city_id)
    JOIN lab_bookings AS LB
        USING (phlebotomist_id)

    WHERE LB.collection_status = 'Collected'
   GROUP BY
        P.phlebotomist_id,
        P.phlebotomist_name,
        C.city_name
),
phlebotomist_ranking AS (
    SELECT
        *,
        DENSE_RANK() OVER (
            PARTITION BY city_name
            ORDER BY total_samples_collected DESC
        ) AS phlebotomist_rank

    FROM phlebotomist_analysis
)

SELECT *
FROM phlebotomist_ranking
WHERE phlebotomist_rank <= 3
ORDER BY city_name, phlebotomist_rank;