SELECT * FROM `superstore_data.cleaned_store` LIMIT 10;
-- Phase 1: Foundation (Basics & Data Integrity)
-- Q1. Overall Business Performance
SELECT 
    ROUND(SUM(sales), 2) AS total_sales,
    ROUND(SUM(profit), 2) AS total_profit,
    SUM(quantity) AS total_quantity,
    COUNT(DISTINCT order_id) AS total_orders
FROM `superstore_data.cleaned_store`;
/*
======================================================================
PHASE 2: CUSTOMER & PRODUCT INSIGHTS
======================================================================
Q1. Top Profitable Products:
    Which specific products are driving the highest net profits for 
    the business, and which ones are causing the most significant losses?
Q2. Customer Segmentation Analysis:
    How do sales, profit margins, and average order values compare 
    across different customer segments (e.g., Consumer, Corporate, 
    Home Office)?
Q3. Product Category & Sub-Category Performance:
    Which product categories and sub-categories generate the highest 
    total revenue versus the highest profit margins?
Q4. High-Value Customer Identification:
    Who are the top 10 customers based on total sales, and what is 
    their overall contribution to the business's total profit?
Q5. Shipping Mode Impact:
    How does the choice of shipping mode (e.g., Same Day, First Class, 
    Standard Class) impact the average profit margin and order 
    processing volume?
======================================================================
*/
--Q1.
SELECT product_name, profit
FROM `superstore_data.cleaned_store`
ORDER BY profit DESC;
--Q2.
SELECT 
  segment,
  ROUND(SUM(sales)) AS total_sales,
  SUM(profit) / SUM(sales) * 100 AS profit_margin,
  SUM(sales) / COUNT(DISTINCT order_id) AS average_order_value
FROM `superstore_data.cleaned_store`
GROUP BY segment
--Q3.
SELECT 
    category, 
    sub_category,
    ROUND(SUM(sales), 2) AS total_revenue,
    ROUND((SUM(profit) / SUM(sales)) * 100, 2) AS profit_margin_percent
FROM `superstore_data.cleaned_store`
GROUP BY category, sub_category
ORDER BY total_revenue DESC;  
--Q4.
SELECT customer_id, 
  customer_name,
  ROUND(SUM(sales), 2) AS total_sales,
  ROUND(SUM(profit), 2) AS total_profit,
FROM `superstore_data.cleaned_store`
GROUP BY customer_id, customer_name
ORDER BY total_sales DESC
LIMIT 10;
--Q5.
SELECT ship_mode,
 ROUND((SUM(profit) / SUM(sales)) * 100, 2) AS avg_profit_margin,
 COUNT(DISTINCT order_id) AS order_processing_volume
FROM `superstore_data.cleaned_store`
GROUP BY ship_mode
ORDER BY avg_profit_margin DESC;
/*
======================================================================
PHASE 3: CORE BUSINESS PERFORMANCE & EXPLORATORY ANALYSIS
======================================================================
Q1. Monthly and Seasonal Sales Trends:
    What are the total sales and total profits on a month-over-month 
    basis, and are there clear seasonal peaks (like holiday surges)?
Q2. Top-Performing Product Sub-Categories:
    Which sub-categories (e.g., Chairs, Phones, Art) generate the 
    highest total revenue and net profit for the business?
Q3. Customer Segment Profitability:
    How does revenue and profit split across our main customer 
    segments (Corporate, Consumer, Home Office)?
Q4. Sales vs. Discount Correlation:
    Does offering higher discounts on products actually translate to 
    higher quantities sold, or does it just destroy our profit margin?
Q5. Order Processing Speed:
    What is the average number of days it takes for an order to ship 
    after it is placed, broken down by individual Shipping Modes?
======================================================================
*/
--Q1.
WITH monthly_financials AS (
  -- Step 1: Get the total sales and profit for every year
  SELECT 
    EXTRACT(MONTH FROM order_date) AS order_month,
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit
  FROM `superstore_data.cleaned_store`
  GROUP BY order_month
)

-- Step 2: Grab the previous year's data using LAG() and calculate growth rates
SELECT
  order_month,
  ROUND(total_sales, 2) AS current_month_sales,
  
  -- Sales YoY Growth Math: ((Current - Previous) / Previous) * 100
  ROUND(
    ((total_sales - LAG(total_sales) OVER(ORDER BY order_month)) 
    / LAG(total_sales) OVER(ORDER BY order_month)) * 100, 2
  ) AS sales_mom_growth_percent,
  
  ROUND(total_profit, 2) AS current_month_profit,
  
  -- Profit YoY Growth Math: ((Current - Previous) / Previous) * 100
  ROUND(
    ((total_profit - LAG(total_profit) OVER(ORDER BY order_month)) 
    / LAG(total_profit) OVER(ORDER BY order_month)) * 100, 2
  ) AS profit_mom_growth_percent

FROM monthly_financials
ORDER BY order_month;
--Q2.
SELECT sub_category,
 ROUND(SUM(sales), 2) AS total_revenue,
 ROUND(SUM(profit), 2) AS net_profit
FROM `superstore_data.cleaned_store`
GROUP BY sub_category
ORDER BY total_revenue DESC; 
--Q3.
SELECT segment,
 ROUND(SUM(sales), 2) AS total_revenue,
 ROUND(SUM(profit), 2) AS net_profit
FROM `superstore_data.cleaned_store` 
GROUP BY segment;
--Q4.
SELECT 
  discount,
  COUNT(order_id) AS total_orders_placed,
  ROUND(AVG(quantity), 1) AS avg_quantity_per_order,
  ROUND(SUM(sales), 2) AS total_sales_revenue,
  ROUND(SUM(profit), 2) AS total_net_profit,
  -- Profit Margin % = (Total Profit / Total Sales) * 100
  ROUND((SUM(profit) / SUM(sales)) * 100, 2) AS profit_margin_percent
FROM `superstore_data.cleaned_store`
GROUP BY discount
ORDER BY discount ASC;
--Q5.
SELECT 
  ship_mode,
  COUNT(order_id) AS total_orders_shipped,
  -- DATE_DIFF calculates: ship_date minus order_date in DAY units
  ROUND(AVG(DATE_DIFF(ship_date, order_date, DAY)), 1) AS avg_days_to_ship
FROM `superstore_data.cleaned_store`
GROUP BY ship_mode
ORDER BY avg_days_to_ship ASC;
/*
======================================================================
PHASE 4: ADVANCED BUSINESS PERFORMANCE & METRICS
======================================================================
Q1. Year-over-Year (YoY) Growth:
    What is the year-over-year growth rate in total sales and net 
    profits for the business across the entire dataset timeline?
Q2. Product Returns Impact:
    Which product categories and customer segments experience the 
    highest return rates, and how much potential profit is lost 
    due to returned items?
Q3. Regional Profitability and Performance:
    Which geographic regions or states are generating the highest 
    profit margins, and where is the business operating at a net loss?
Q4. Customer Retention and Cohort Analysis:
    How many customers make repeat purchases over time, and what is 
    the average time gap (in days) between a customer's first and 
    second order?
Q5. Discount Strategy Optimization:
    How do different discount levels (e.g., 0%, 10%, 20%, 50%+) 
    correlate with overall sales volume and total net profitability?
======================================================================
*/
--Q1.
WITH yearly_financials AS (
  -- Step 1: Get the total sales and profit for every year
  SELECT 
    EXTRACT(YEAR FROM order_date) AS order_year,
    SUM(sales) AS total_sales,
    SUM(profit) AS total_profit
  FROM `superstore_data.cleaned_store`
  GROUP BY order_year
)

-- Step 2: Grab the previous year's data using LAG() and calculate growth rates
SELECT
  order_year,
  ROUND(total_sales, 2) AS current_year_sales,
  
  -- Sales YoY Growth Math: ((Current - Previous) / Previous) * 100
  ROUND(
    ((total_sales - LAG(total_sales) OVER(ORDER BY order_year)) 
    / LAG(total_sales) OVER(ORDER BY order_year)) * 100, 2
  ) AS sales_yoy_growth_percent,
  
  ROUND(total_profit, 2) AS current_year_profit,
  
  -- Profit YoY Growth Math: ((Current - Previous) / Previous) * 100
  ROUND(
    ((total_profit - LAG(total_profit) OVER(ORDER BY order_year)) 
    / LAG(total_profit) OVER(ORDER BY order_year)) * 100, 2
  ) AS profit_yoy_growth_percent

FROM yearly_financials
ORDER BY order_year;
--Q2.
SELECT 
  category,
  segment,
  -- 1. Total transactional records processed
  COUNT(order_id) AS total_orders,
  
  -- 2. Number of transactions that resulted in a net loss (returns/refunds/damage)
  COUNTIF(profit < 0) AS loss_transactions,
  
  -- 3. Percentage of business transactions resulting in financial drain
  ROUND((COUNTIF(profit < 0) / COUNT(order_id)) * 100, 2) AS loss_rate_percent,
  
  -- 4. Exact amount of absolute profit lost on these bad orders
  ROUND(ABS(SUM(CASE WHEN profit < 0 THEN profit ELSE 0 END)), 2) AS total_lost_profit

FROM `superstore_data.cleaned_store`
GROUP BY category, segment
ORDER BY loss_rate_percent DESC;
--Q3.
SELECT 
  region,
  state_province, -- Fixed from 'state' to match your schema!
  ROUND(SUM(sales), 2) AS total_sales,
  ROUND(SUM(profit), 2) AS total_profit,
  -- Profit Margin Math: (Total Profit / Total Sales) * 100
  ROUND((SUM(profit) / SUM(sales)) * 100, 2) AS profit_margin_percent
FROM `superstore_data.cleaned_store`
GROUP BY region, state_province
ORDER BY profit_margin_percent ASC;
--Q4.
WITH customer_order_timeline AS (
  SELECT 
    customer_id,
    customer_name,
    order_date,
    -- Rank orders per customer chronologically
    ROW_NUMBER() OVER(PARTITION BY customer_id ORDER BY order_date) AS order_sequence,
    -- Grab the date of the next order right inline
    LEAD(order_date) OVER(PARTITION BY customer_id ORDER BY order_date) AS next_order_date
  FROM `superstore_data.cleaned_store`
)
SELECT 
  COUNT(DISTINCT customer_id) AS total_repeat_customers,
  -- Calculate the average day gap between Order #1 and Order #2
  ROUND(AVG(DATE_DIFF(next_order_date, order_date, DAY)), 1) AS avg_days_between_first_and_second_order
FROM customer_order_timeline
WHERE order_sequence = 1 AND next_order_date IS NOT NULL;
--Q5.
WITH discount_buckets AS (
  SELECT 
    sales,
    profit,
    CASE 
      WHEN discount = 0 THEN '0% No Discount'
      WHEN discount > 0 AND discount <= 0.2 THEN '0% - 20% Low Discount'
      WHEN discount > 0.2 AND discount <= 0.5 THEN '20% - 50% Moderate Discount'
      WHEN discount > 0.5 THEN '50%+ High Discount'
      ELSE 'Other'
    END AS discount_tier
  FROM `superstore_data.cleaned_store`
)
SELECT 
  discount_tier,
  COUNT(*) AS total_items_sold,
  ROUND(SUM(sales), 2) AS total_sales_revenue,
  ROUND(SUM(profit), 2) AS total_net_profit,
  ROUND((SUM(profit) / SUM(sales)) * 100, 2) AS tier_profit_margin_percent
FROM discount_buckets
GROUP BY discount_tier
ORDER BY discount_tier;
/*
======================================================================
PHASE 5: CUSTOMER BEHAVIOR & PRODUCT CORRELATION ANALYTICS
======================================================================
Q1. Customer Lifetime Value (CLV) Tiers:
    How can we segment our customers into High, Medium, and Low-value 
    tiers based on their total historical spend, and what is the 
    average profit contribution of each tier?
Q2. Product Market Basket Analysis (Co-Purchasing Patterns):
    Which individual products or sub-categories are most frequently 
    purchased together within the same unique order?
Q3. Shipping Efficiency and Delay Analysis:
    What is the average shipping delay (days between order date and 
    ship date) across different shipping modes, and does this delay 
    impact customer return/loss rates?
Q4. High-Value Customer Acquisition Timeline:
    In which specific months or quarters does the business successfully 
    acquire the highest concentration of customers who eventually 
    become top-tier spenders?
Q5. Inventory Movement Velocity:
    Based on seasonal sales volume, which sub-categories experience 
    the highest turnover speed in Q4 (holiday season) versus Q1?
======================================================================
*/
--Q1.
WITH customer_spending AS (
  SELECT 
    customer_id,
    SUM(sales) AS total_spend,
    SUM(profit) AS total_profit
  FROM `superstore_data.cleaned_store`
  GROUP BY customer_id
),
customer_tiers AS (
  SELECT 
    customer_id,
    total_spend,
    total_profit,
    CASE 
      WHEN total_spend >= 5000 THEN 'High-Value (>= 5000)'
      WHEN total_spend >= 1500 AND total_spend < 5000 THEN 'Medium-Value (1500-4999)'
      ELSE 'Low-Value (< 1500)'
    END AS clv_tier
  FROM customer_spending
)
SELECT 
  clv_tier,
  COUNT(customer_id) AS total_customers,
  ROUND(SUM(total_spend), 2) AS total_tier_sales,
  ROUND(SUM(total_profit), 2) AS total_tier_profit,
  ROUND(AVG(total_profit), 2) AS avg_profit_per_customer
FROM customer_tiers
GROUP BY clv_tier
ORDER BY total_tier_sales DESC;
--Q2.
SELECT 
  a.sub_category AS product_a,
  b.sub_category AS product_b,
  COUNT(DISTINCT a.order_id) AS times_purchased_together
FROM `superstore_data.cleaned_store` AS a
JOIN `superstore_data.cleaned_store` AS b
  ON a.order_id = b.order_id 
  AND a.sub_category < b.sub_category -- Avoids duplicates and self-matching
GROUP BY product_a, product_b
ORDER BY times_purchased_together DESC
LIMIT 10; -- Displays the top 10 most common combinations
--Q3.
SELECT 
  ship_mode,
  ROUND(AVG(DATE_DIFF(ship_date, order_date, DAY)), 1) AS avg_days_to_ship,
  COUNT(order_id) AS total_orders,
  COUNTIF(profit < 0) AS financial_loss_orders,
  ROUND((COUNTIF(profit < 0) / COUNT(order_id)) * 100, 2) AS loss_rate_percent
FROM `superstore_data.cleaned_store`
GROUP BY ship_mode
ORDER BY avg_days_to_ship ASC;
--Q4.
WITH customer_first_order AS (
  SELECT 
    customer_id,
    SUM(sales) AS lifetime_spend,
    MIN(order_date) AS first_purchase_date
  FROM `superstore_data.cleaned_store`
  GROUP BY customer_id
)
SELECT 
  -- Extracting the Year and Month format (YYYY-MM) from the acquisition date
  FORMAT_DATE('%Y-%m', first_purchase_date) AS acquisition_month,
  COUNT(customer_id) AS total_new_customers_acquired,
  COUNTIF(lifetime_spend >= 5000) AS high_value_customers_acquired,
  ROUND((COUNTIF(lifetime_spend >= 5000) / COUNT(customer_id)) * 100, 2) AS high_value_conversion_rate
FROM customer_first_order
GROUP BY acquisition_month
ORDER BY high_value_customers_acquired DESC;
--Q5.
SELECT 
  sub_category,
  -- Matching string months for Q1 (Adjusting to check for both '1' and '01' formats)
  SUM(CASE WHEN order_month IN ('1', '01', '2', '02', '3', '03') THEN quantity ELSE 0 END) AS q1_items_sold,
  
  -- Matching string months for Q4
  SUM(CASE WHEN order_month IN ('10', '11', '12') THEN quantity ELSE 0 END) AS q4_items_sold,
  
  -- Calculate the volume jump between seasons
  (SUM(CASE WHEN order_month IN ('10', '11', '12') THEN quantity ELSE 0 END) - 
   SUM(CASE WHEN order_month IN ('1', '01', '2', '02', '3', '03') THEN quantity ELSE 0 END)) AS seasonal_volume_increase
FROM `superstore_data.cleaned_store`
GROUP BY sub_category
ORDER BY seasonal_volume_increase DESC;
