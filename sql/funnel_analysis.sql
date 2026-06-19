CREATE TABLE user_events (
	event_id INTEGER,
	user_id INTEGER,
	event_type VARCHAR(50),
	event_date TIMESTAMP,
	product_id INTEGER,
	amount NUMERIC(8,2),
	traffic_source VARCHAR(50)
);

--dataset size
SELECT count(*) as total_rows from user_events;

SELECT * FROM user_events LIMIT 50;

--distinct users
SELECT count(DISTINCT user_id) FROM user_events;

--missing values
SELECT 
count(*) FILTER(WHERE event_id IS NULL) as event_id_nulls,
count(*) FILTER(WHERE user_id IS NULL) as user_id_nulls,
count(*) FILTER(WHERE event_type IS NULL) as event_type_nulls,
count(*) FILTER(WHERE event_date IS NULL) as event_date_nulls,
count(*) FILTER(WHERE amount IS NULL) as amount_nulls
FROM user_events;

--duplicate values
SELECT event_id, count(*) 
from user_events
group by event_id
having count(*)>1;

--define sales funnel and the different stages
select distinct(event_type) from user_events;

WITH funnel_stages AS(
	select
		count(distinct case when event_type = 'page_view' then user_id end) as stage_1_view,
		count(distinct case when event_type = 'add_to_cart' then user_id end) as stage_2_cart,
		count(distinct case when event_type = 'checkout_start' then user_id end) as stage_3_checkout,
		count(distinct case when event_type = 'payment_info' then user_id end) as stage_4_payment,
		count(distinct case when event_type = 'purchase' then user_id end) as stage_5_purchase
	from user_events
	where event_date>= (select max(event_date) - interval '30 days' from user_events)
)
select * from funnel_stages;

--conversion rates through funnel
WITH funnel_stages AS(
	select
		count(distinct case when event_type = 'page_view' then user_id end) as stage_1_view,
		count(distinct case when event_type = 'add_to_cart' then user_id end) as stage_2_cart,
		count(distinct case when event_type = 'checkout_start' then user_id end) as stage_3_checkout,
		count(distinct case when event_type = 'payment_info' then user_id end) as stage_4_payment,
		count(distinct case when event_type = 'purchase' then user_id end) as stage_5_purchase
	from user_events
	where event_date>= (select max(event_date) - interval '30 days' from user_events)
)
select 
	stage_1_view, stage_2_cart, 
	round(stage_2_cart *100.0/stage_1_view,2) as view_to_cart,
	stage_3_checkout,
	round(stage_3_checkout *100.0/stage_2_cart,2) as cart_to_checkout,
	stage_4_payment,
	round(stage_4_payment *100.0/stage_3_checkout,2) as checkout_to_payment,
	stage_5_purchase,
	round(stage_5_purchase *100.0/stage_4_payment,2) as payment_to_purchase,
	round(stage_5_purchase * 100.0 / stage_1_view,2) as view_to_purchase
from funnel_stages;

--funnel by source
select distinct traffic_source from user_events;

WITH source_funnel AS (
	select
		traffic_source,
		count(distinct case when event_type = 'page_view' then user_id end) as views,
		count(distinct case when event_type = 'add_to_cart' then user_id end) as carts,
		count(distinct case when event_type = 'purchase' then user_id end) as purchases
		from user_events
		where event_date >= (select max(event_date)-interval '30 days' from user_events)
		group by traffic_source
)
select traffic_source,
		views,
		carts,
		round(carts*100.0/views,2) as view_to_cart_rate,
		purchases,
		round(purchases*100.0/carts,2) as cart_to_purchase_rate,
		round(purchases*100.0/views,2) as view_to_purchase_rate
from source_funnel
order by purchases desc;

--- time to conversion analysis
WITH user_journey AS (
	select
		user_id,
		MIN(case when event_type = 'page_view' then event_date end) as view_time,
		MIN(case when event_type = 'add_to_cart' then event_date end) as cart_time,
		MIN(case when event_type = 'purchase' then event_date end) as purchase_time
		from user_events
		where event_date >= (select max(event_date)-interval '30 days' from user_events)
		group by user_id
		having MIN(case when event_type = 'purchase' then event_date end) is not null
)
SELECT
    COUNT(*) AS converted_users,
    AVG(cart_time - view_time) AS avg_view_to_cart_time,
    AVG(purchase_time - cart_time) AS avg_cart_to_purchase_time,
    AVG(purchase_time - view_time) AS avg_total_journey_time
FROM user_journey;

---revenue funnel analysis
WITH funnel_revenue AS (
	SELECT
		COUNT(DISTINCT CASE WHEN event_type = 'page_view' THEN user_id END) AS total_visitors,
		COUNT(DISTINCT CASE WHEN event_type = 'purchase' THEN user_id END) AS total_buyers,
		SUM(CASE WHEN event_type = 'purchase' THEN amount END) as total_revenue,
		COUNT(CASE WHEN event_type = 'purchase' THEN 1 END) as total_orders
	FROM user_events
	WHERE event_date >= (SELECT MAX(event_date)-interval '30 days' FROM user_events)
)
SELECT 
	total_visitors,
	total_buyers,
	total_orders,
	total_revenue,
	total_revenue/total_orders AS avg_order_value,
	total_revenue/total_buyers AS revenue_per_buyer,
	total_revenue/total_visitors AS revenue_per_visitor
FROM funnel_revenue;