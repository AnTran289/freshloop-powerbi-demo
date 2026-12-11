-- Run from the repository root with DuckDB: .read sql/reporting.sql
CREATE OR REPLACE VIEW orders AS
SELECT order_id, CAST(order_date AS DATE) AS order_date, business, status
FROM read_csv('data/orders.csv', all_varchar = true);

CREATE OR REPLACE VIEW mobile_activity AS
SELECT CAST(activity_date AS DATE) AS activity_date,
       CAST(tracked_installs AS INTEGER) AS tracked_installs,
       CAST(daily_active_ids AS INTEGER) AS daily_active_ids
FROM read_csv('data/mobile_activity.csv', all_varchar = true);

CREATE OR REPLACE VIEW deals AS
SELECT deal_id, deal_name, source_business, CAST(deal_date AS DATE) AS deal_date,
       deal_status, CAST(stock_units AS INTEGER) AS stock_units
FROM read_csv('data/deals.csv', all_varchar = true);

-- Orders Overview: daily order volume and completion rate for the selected dates.
SELECT order_date, count(DISTINCT order_id) AS total_orders,
       count(DISTINCT order_id) FILTER (WHERE status = 'completed') AS completed_orders,
       round(100.0 * completed_orders / nullif(total_orders, 0), 1) AS completion_pct
FROM orders
GROUP BY order_date
ORDER BY order_date;

-- Mobile Activity: daily metrics and a selected-period summary. Active IDs are daily counts.
SELECT activity_date, tracked_installs, daily_active_ids
FROM mobile_activity
ORDER BY activity_date;

SELECT sum(tracked_installs) AS tracked_installs,
       arg_max(daily_active_ids, activity_date) AS latest_daily_active_ids
FROM mobile_activity;

-- Deals Overview: apply an optional listing-date and/or business filter before grouping.
SELECT source_business, count(DISTINCT deal_id) AS total_deals,
       count(DISTINCT deal_id) FILTER (WHERE deal_status = 'active') AS active_listings,
       count(DISTINCT deal_id) FILTER (WHERE deal_status = 'active' AND stock_units > 0) AS active_in_stock
FROM deals
GROUP BY source_business
ORDER BY total_deals DESC, source_business;
