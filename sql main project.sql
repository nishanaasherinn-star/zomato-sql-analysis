USE ZOMATO_DB;
SELECT * FROM restaurant;
-- CHECK NULL VALUES-- 
SELECT COUNT(*) AS total_restaurants FROM restaurant;
SELECT COUNT(*) AS null_id FROM restaurant WHERE restaurant_id IS NULL;
SELECT COUNT(*) AS null_name FROM restaurant WHERE restaurant_name IS NULL;
SELECT COUNT(*) AS null_city FROM restaurant WHERE city IS NULL;
SELECT COUNT(*) AS null_rating FROM restaurant WHERE rating IS NULL;
SELECT COUNT(*) AS null_rating_count FROM restaurant WHERE rating_count IS NULL;
SELECT COUNT(*) AS null_cost FROM restaurant WHERE cost IS NULL;
SELECT COUNT(*) AS null_cuisine FROM restaurant WHERE cuisine IS NULL;
SELECT COUNT(*) AS null_link FROM restaurant WHERE link IS NULL;
SELECT COUNT(*) AS null_address FROM restaurant WHERE address IS NULL;
SELECT COUNT(*) AS null_menu FROM restaurant WHERE menu IS NULL;
-- CHECK DUPLICATE VALUES --
SELECT restaurant_id,COUNT(*) AS duplicate_count FROM restaurant GROUP BY restaurant_id HAVING COUNT(*) > 1;
-- REMOVE EXTRA SPACE--
SELECT * FROM restaurant WHERE restaurant_name <> TRIM(restaurant_name)
   OR city <> TRIM(city)
   OR cuisine <> TRIM(cuisine)
   OR address <> TRIM(address);
   -- FIND WHICH COLUM IS HAVE EXTRA SPACE--
   SELECT restaurant_id, restaurant_name, 
   restaurant_name <> TRIM(restaurant_name) AS name_space,
    city <> TRIM(city) AS city_space,
    cuisine <> TRIM(cuisine) AS cuisine_space,
    address <> TRIM(address) AS address_space FROM restaurant WHERE restaurant_name <> TRIM(restaurant_name)
   OR city <> TRIM(city)
   OR cuisine <> TRIM(cuisine)
   OR address <> TRIM(address);
   -- CLEAN ADRESS COLUM--
   set sql_safe_updates=0;
   UPDATE restaurant SET address = TRIM(address) WHERE address <> TRIM(address);
SELECT * FROM restaurant WHERE address <> TRIM(address);
-- check colum typ--
DESCRIBE restaurant;
SELECT DISTINCT rating FROM restaurant;
SELECT DISTINCT rating_count FROM restaurant;
SELECT DISTINCT cost FROM restaurant;
SET SQL_SAFE_UPDATES = 0;

-- Step 1: Allow NULL values before cleaning
ALTER TABLE restaurant
  MODIFY COLUMN rating VARCHAR(10) NULL,
  MODIFY COLUMN rating_count VARCHAR(30) NULL,
  MODIFY COLUMN cost VARCHAR(20) NULL,
  MODIFY COLUMN lic_no VARCHAR(20) NULL;

-- Step 2: Clean rating, cost, and lic_no columns
UPDATE restaurant
SET rating = NULL
WHERE TRIM(rating) IN ('--', '', 'NA', 'N/A');

UPDATE restaurant
SET cost = NULLIF(TRIM(REPLACE(REPLACE(cost, '₹', ''), ',', '')), '');

UPDATE restaurant
SET lic_no = NULL
WHERE TRIM(lic_no) = 'license' OR TRIM(lic_no) = '';

-- Step 3: Change data types to numeric
ALTER TABLE restaurant
  MODIFY COLUMN rating DECIMAL(2,1) NULL,
  MODIFY COLUMN cost INT NULL;
  -- Check data types after ALTER
DESCRIBE restaurant;

-- Check averages, counts, and missing values
SELECT 
    COUNT(*) AS total_rows,
    COUNT(rating) AS valid_ratings,
    ROUND(AVG(rating), 2) AS avg_rating,
    COUNT(cost) AS valid_costs,
    ROUND(AVG(cost), 2) AS avg_cost,
    MIN(cost) AS min_cost,
    MAX(cost) AS max_cost
FROM restaurant;
select * from restaurant;
-- =======================================================
-- ========================================================
SET SQL_SAFE_UPDATES = 0;

-- Check structure and data types
DESCRIBE food;

-- Preview sample rows
SELECT * FROM food;

-- Check total rows and obvious NULL/empty values
SELECT
    COUNT(*) AS total_rows,
    SUM(CASE WHEN f_id IS NULL OR TRIM(f_id) = '' THEN 1 ELSE 0 END) AS missing_f_id,
    SUM(CASE WHEN item IS NULL OR TRIM(item) = '' THEN 1 ELSE 0 END) AS missing_item,
    SUM(CASE WHEN veg_or_non_veg IS NULL OR TRIM(veg_or_non_veg) = '' THEN 1 ELSE 0 END) AS missing_veg_flag
FROM food;

-- Check duplicate primary/ID keys (replace f_id if your column name differs)
SELECT f_id, COUNT(*) AS cnt
FROM food
GROUP BY f_id
HAVING COUNT(*) > 1;

-- Check leading/trailing spaces
SELECT *
FROM food
WHERE item <> TRIM(item)
   OR veg_or_non_veg <> TRIM(veg_or_non_veg);
   -- Check distinct values in veg_or_non_veg column
SELECT DISTINCT veg_or_non_veg
FROM food;
-- ==============================================
-- =============================================
-- Check structure and data types
DESCRIBE orders;

-- Preview sample rows
SELECT * FROM orders;

-- Check total rows and basic missing/NULL checks
SELECT COUNT(*) AS total_rows FROM orders;
-- 1. Check duplicate order_id values
SELECT order_id, COUNT(*) AS cnt
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;

-- 2. Check NULL or blank values without using SUM
SELECT *
FROM orders
WHERE order_id IS NULL
   OR order_date IS NULL
   OR sales_qty IS NULL
   OR sales_amount IS NULL
   OR currency IS NULL
   OR TRIM(currency) = ''
   OR user_id IS NULL
   OR restaurant_id IS NULL;

-- 3. Check distinct currencies and extra spaces
SELECT DISTINCT currency, LENGTH(currency) AS len_val
FROM orders;

-- 4. Check negative or zero sales_qty and sales_amount
SELECT *
FROM orders
WHERE sales_qty <= 0
   OR sales_amount <= 0;

-- 5. Check date range
SELECT MIN(order_date) AS min_date, MAX(order_date) AS max_date
FROM orders;
-- Trim hidden spaces or stray characters from currency values
UPDATE orders
SET currency = TRIM(currency)
WHERE currency <> TRIM(currency);

-- Verify distinct cleaned currencies
SELECT DISTINCT currency, CHAR_LENGTH(currency) AS char_len
FROM orders;
-- Remove hidden control characters and extra spaces from currency
UPDATE orders
SET currency = TRIM(REPLACE(REPLACE(REPLACE(currency, '\r', ''), '\n', ''), '\t', ''));

-- Verify currency values and byte lengths again
SELECT DISTINCT currency, LENGTH(currency) AS byte_len, CHAR_LENGTH(currency) AS char_len
FROM orders;
-- =====================================================================
-- =====================================================================
-- Check structure and data types of menu
DESCRIBE menu;

-- Preview sample rows
SELECT * FROM menu;

-- Check total rows and NULL/blank values
SELECT COUNT(*) AS total_rows FROM menu;

SELECT *
FROM menu
WHERE menu_id IS NULL
   or restaurant_id IS NULL
   OR f_id IS NULL
   OR price IS NULL;

-- Check duplicate menu_id values
SELECT menu_id, COUNT(*) AS cnt
FROM menu
GROUP BY menu_id
HAVING COUNT(*) > 1;
-- 1. Check exact duplicate rows across all columns
SELECT menu_id, restaurant_id, f_id, cuisine, price, COUNT(*) AS cnt
FROM menu
GROUP BY menu_id, restaurant_id, f_id, cuisine, price
HAVING COUNT(*) > 1;

-- 2. Check invalid prices (zero or negative) and leading/trailing spaces
SELECT *
FROM menu
WHERE price <= 0
   OR cuisine <> TRIM(cuisine)
   OR TRIM(cuisine) = '';

-- 3. Check orphan f_id records not matching food table (subset check)
SELECT COUNT(*) AS unmatched_food_items
FROM menu m
LEFT JOIN food f ON m.f_id = f.f_id
WHERE f.f_id IS NULL;
-- ==============================================================
-- ================================================================
-- 1. Check structure and data types
DESCRIBE users;

-- 2. Preview sample rows
SELECT * FROM users LIMIT 15;

-- 3. Check total rows
SELECT COUNT(*) AS total_rows FROM users;

-- 4. Check duplicate user_id values
SELECT user_id, COUNT(*) AS cnt
FROM users
GROUP BY user_id
HAVING COUNT(*) > 1;

-- 5. Check NULL or blank values across columns
SELECT *
FROM users
WHERE user_id IS NULL
   OR TRIM(CAST(user_id AS CHAR)) = '';
   -- 1. Check leading/trailing spaces or blank strings in text columns
SELECT *
FROM users
WHERE user_name <> TRIM(user_name)
   OR email <> TRIM(email)
   OR gender <> TRIM(gender)
   OR marital_status <> TRIM(marital_status)
   OR occupation <> TRIM(occupation)
   OR monthly_income <> TRIM(monthly_income)
   OR educational_qualifications <> TRIM(educational_qualifications)
   OR TRIM(user_name) = ''
   OR TRIM(email) = '';

-- 2. Check distinct categorical values (to spot typos or casing mismatches)
SELECT DISTINCT gender FROM users;
SELECT DISTINCT marital_status FROM users;
SELECT DISTINCT occupation FROM users;
SELECT DISTINCT monthly_income FROM users;
SELECT DISTINCT educational_qualifications FROM users;

-- 3. Check unusual age or family_size values
SELECT *
FROM users
WHERE age < 10 OR age > 100
   OR family_size <= 0;

-- 4. Check unmatched user_id records in orders (subset check)
SELECT COUNT(*) AS unmatched_order_users
FROM orders o
LEFT JOIN users u ON o.user_id = u.user_id
WHERE u.user_id IS NULL;
-- Fix spelling typo in occupation
UPDATE users
SET occupation = 'Self Employed'
WHERE occupation = 'Self Employeed';
-- ==============================================================================
-- ===============================================================================
-- ==============================================================================
USE zomato_db;

-- Q1: What is the total number of restaurants, food items, users, menu entries, and orders?
SELECT 'restaurant' AS table_name, COUNT(*) AS total_rows FROM restaurant
UNION ALL
SELECT 'food', COUNT(*) FROM food
UNION ALL
SELECT 'users', COUNT(*) FROM users
UNION ALL
SELECT 'menu', COUNT(*) FROM menu
UNION ALL
SELECT 'orders', COUNT(*) FROM orders;

-- Q2: What is the minimum, maximum, and average price of items in the menu table?
SELECT
    MIN(price) AS min_price,
    MAX(price) AS max_price,
    ROUND(AVG(price), 2) AS avg_price
FROM menu;

-- Q3: How many Veg and Non-veg items exist in the food table?
SELECT
    veg_or_non_veg,
    COUNT(*) AS total_items
FROM food
GROUP BY veg_or_non_veg;

-- Q4: What is the earliest and latest order date, and total valid orders in INR?
SELECT
    MIN(order_date) AS first_order_date,
    MAX(order_date) AS last_order_date,
    COUNT(*) AS total_inr_orders
FROM orders
WHERE currency = 'INR' AND sales_amount > 0;

-- Q5: What is the average age and average family size of users?
SELECT
    ROUND(AVG(age), 1) AS avg_age,
    ROUND(AVG(family_size), 1) AS avg_family_size
FROM users;
USE zomato_db;

-- Q6: How many orders and how much positive revenue are recorded for each currency?
SELECT
    currency,
    COUNT(*) AS total_orders,
    SUM(sales_amount) AS total_revenue
FROM orders
WHERE sales_amount > 0
GROUP BY currency;

-- Q7: How many users belong to each occupation category?
SELECT
    occupation,
    COUNT(*) AS user_count
FROM users
GROUP BY occupation
ORDER BY user_count DESC;

-- Q8: What is the user count across different monthly income brackets?
SELECT
    monthly_income,
    COUNT(*) AS user_count
FROM users
GROUP BY monthly_income
ORDER BY user_count DESC;

-- Q9: Which 10 cuisines appear most frequently in the menu table?
SELECT
    cuisine,
    COUNT(*) AS menu_count
FROM menu
GROUP BY cuisine
ORDER BY menu_count DESC
LIMIT 10;

-- Q10: Which 10 menu items have the highest price?
SELECT
    menu_id,
    restaurant_id,
    cuisine,
    price
FROM menu
ORDER BY price DESC
LIMIT 10;
USE zomato_db;

-- Q11: How many orders fall into Valid, Zero, and Negative/Refund categories?
SELECT
    CASE
        WHEN sales_amount < 0 THEN 'Negative / Refund'
        WHEN sales_amount = 0 THEN 'Zero Amount'
        ELSE 'Valid Positive'
    END AS order_status,
    COUNT(*) AS order_count
FROM orders
GROUP BY order_status;

-- Q12: How many INR orders fall into Low, Medium, and High order value tiers?
SELECT
    CASE
        WHEN sales_amount < 500 THEN 'Low (<500)'
        WHEN sales_amount BETWEEN 500 AND 2000 THEN 'Medium (500-2000)'
        ELSE 'High (>2000)'
    END AS order_tier,
    COUNT(*) AS order_count,
    SUM(sales_amount) AS total_inr_revenue
FROM orders
WHERE currency = 'INR' AND sales_amount > 0
GROUP BY order_tier
ORDER BY total_inr_revenue DESC;

-- Q13: Which 10 restaurants generated the highest matched INR revenue?
SELECT
    r.restaurant_id,
    r.restaurant_name AS restaurant_name,
    COUNT(o.order_id) AS matched_orders,
    SUM(o.sales_amount) AS total_inr_revenue
FROM orders o
INNER JOIN restaurant r ON o.restaurant_id = r.restaurant_id
WHERE o.currency = 'INR' AND o.sales_amount > 0
GROUP BY r.restaurant_id, r.restaurant_name
ORDER BY total_inr_revenue DESC
LIMIT 10;

-- Q14: What is the average menu price for Veg vs Non-veg items (matched records)?
SELECT
    f.veg_or_non_veg,
    COUNT(*) AS matched_items,
    ROUND(AVG(m.price), 2) AS avg_price
FROM menu m
INNER JOIN food f ON m.f_id = f.f_id
GROUP BY f.veg_or_non_veg;

-- Q15: What is the matched order count and INR spend by user gender and marital status?
SELECT
    u.gender,
    u.marital_status,
    COUNT(o.order_id) AS matched_orders,
    SUM(o.sales_amount) AS total_inr_spend
FROM orders o
INNER JOIN users u ON o.user_id = u.user_id
WHERE o.currency = 'INR' AND o.sales_amount > 0
GROUP BY u.gender, u.marital_status
ORDER BY total_inr_spend DESC;
USE zomato_db;

-- Q16: What is the monthly INR revenue, cumulative revenue, and month-over-month growth percentage?
WITH monthly_inr AS (
    SELECT
        DATE_FORMAT(order_date, '%Y-%m') AS order_month,
        SUM(sales_amount) AS revenue
    FROM orders
    WHERE currency = 'INR' AND sales_amount > 0
    GROUP BY order_month
)
SELECT
    order_month,
    revenue,
    SUM(revenue) OVER (ORDER BY order_month) AS cumulative_revenue,
    ROUND(
        (revenue - LAG(revenue) OVER (ORDER BY order_month))
        / NULLIF(LAG(revenue) OVER (ORDER BY order_month), 0) * 100,
        2
    ) AS mom_growth_pct
FROM monthly_inr
ORDER BY order_month;

-- Q17: Which are the top 3 highest-revenue matched restaurants within each order year?
WITH yearly_rest AS (
    SELECT
        YEAR(o.order_date) AS order_year,
        r.restaurant_id,
        r.restaurant_name AS restaurant_name,
        SUM(o.sales_amount) AS total_inr_revenue,
        DENSE_RANK() OVER (
            PARTITION BY YEAR(o.order_date)
            ORDER BY SUM(o.sales_amount) DESC
        ) AS rnk
    FROM orders o
    INNER JOIN restaurant r ON o.restaurant_id = r.restaurant_id
    WHERE o.currency = 'INR' AND o.sales_amount > 0
    GROUP BY YEAR(o.order_date), r.restaurant_id, r.restaurant_name
)
SELECT order_year, restaurant_id, restaurant_name, total_inr_revenue, rnk
FROM yearly_rest
WHERE rnk <= 3
ORDER BY order_year, rnk;

-- Q18: Which cuisines have an average menu price higher than the overall average menu price?
SELECT
    cuisine,
    ROUND(AVG(price), 2) AS cuisine_avg_price
FROM menu
GROUP BY cuisine
HAVING AVG(price) > (SELECT AVG(price) FROM menu)
ORDER BY cuisine_avg_price DESC;

-- Q19: What percentage of total matched INR revenue does each top restaurant contribute?
WITH rest_rev AS (
    SELECT
        r.restaurant_id,
        r.restaurant_name AS restaurant_name,
        SUM(o.sales_amount) AS revenue
    FROM orders o
    INNER JOIN restaurant r ON o.restaurant_id = r.restaurant_id
    WHERE o.currency = 'INR' AND o.sales_amount > 0
    GROUP BY r.restaurant_id, r.restaurant_name
)
SELECT
    restaurant_id,
    restaurant_name,
    revenue,
    ROUND(revenue * 100.0 / SUM(revenue) OVER (), 2) AS revenue_share_pct
FROM rest_rev
ORDER BY revenue DESC
LIMIT 15;

-- Q20: Which matched users have total spending above the average matched user spend?
WITH user_spend AS (
    SELECT
        u.user_id,
        u.user_name,
        u.occupation,
        SUM(o.sales_amount) AS total_spend
    FROM orders o
    INNER JOIN users u ON o.user_id = u.user_id
    WHERE o.sales_amount > 0
    GROUP BY u.user_id, u.user_name, u.occupation
)
SELECT
    user_id,
    user_name,
    occupation,
    total_spend
FROM user_spend
WHERE total_spend > (SELECT AVG(total_spend) FROM user_spend)
ORDER BY total_spend DESC
LIMIT 20;
-- ============================================================================================================


-- ======================================================================================================
-- Key Insights
-- Total sales: 4,949 valid INR orders worth about 92.5 million INR (Q4, Q6).
-- January 2018 was the biggest month with 10.4 million, which is 673% more than December 2017. 2018 was the best year. This shows that sales are not steady.
-- No single restaurant dominates. The top one has only 1.7% of sales and the top 10 together have 11.8%. So Zomato does not depend on a few restaurants.
-- Big orders bring almost all the money. Small orders (below 500) add very little.
-- 53% of the users are students, and they make about 64% of the spend.
-- There are many more Veg items than Non-veg. But the average price of a non-veg item is about 205, against 152 for veg.
-- Some cuisines are priced above the menu average of about 155
-- For example "Combo, Chinese" has an average price of 569. These cuisines raise the value of an order.

-- Recommendations
-- Give free delivery or a small discount when an order passes a set amount, and suggest add-ons at checkout.
-- Start offers before busy months like January. In slow months, use bundle deals and coupons.
-- Give students discounts and loyalty points, because many of them have a low income.
-- Show premium cuisines and non-veg dishes more, because they have higher prices.
-- Run local campaigns in the top areas (Vastrapur, Navrangpura, Bopal), then copy what works elsewhere.
-- Ask customers to rate every order, because 3,097 of 5,000 restaurants have no rating

SELECT * FROM restaurant;
SELECT * FROM orders;
SELECT * FROM users;
SELECT * FROM menu;
SELECT * FROM food;
-- ===========================================================================
