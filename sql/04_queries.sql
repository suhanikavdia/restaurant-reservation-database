-- 1. Top-selling dishes by quantity, with revenue
SELECT m.item_name,
       SUM(oi.quantity)                 AS dishes_sold,
       SUM(oi.quantity * oi.unit_price) AS revenue,
       RANK() OVER (ORDER BY SUM(oi.quantity) DESC) AS sales_rank
FROM order_item oi
JOIN menu_item m USING (item_id)
GROUP BY m.item_name
ORDER BY dishes_sold DESC, revenue DESC
LIMIT 10;

-- 2. Dishes that never appear in an itemized order (candidates to remove and reduce waste)
SELECT m.item_name, m.price
FROM menu_item m
LEFT JOIN order_item oi USING (item_id)
WHERE oi.item_id IS NULL
ORDER BY m.item_name;

-- 3. Expected demand: average guests per open day, by day of the week
WITH daily AS (
    SELECT reservation_date, COUNT(*) AS reservations, SUM(guests) AS guests
    FROM reservation
    GROUP BY reservation_date
)
SELECT TO_CHAR(reservation_date, 'FMDay') AS weekday,
       COUNT(*)                           AS days_observed,
       ROUND(AVG(reservations), 1)        AS avg_reservations,
       ROUND(AVG(guests), 1)              AS avg_guests
FROM daily
GROUP BY TO_CHAR(reservation_date, 'FMDay'), EXTRACT(ISODOW FROM reservation_date)
ORDER BY EXTRACT(ISODOW FROM reservation_date);

-- 4. Guests per day with a moving average over the last 7 open days
SELECT reservation_date,
       SUM(guests) AS guests,
       ROUND(AVG(SUM(guests)) OVER (ORDER BY reservation_date ROWS BETWEEN 6 PRECEDING AND CURRENT ROW), 1) AS moving_avg
FROM reservation
GROUP BY reservation_date
ORDER BY reservation_date;

-- 5. Tables booked more than once on the same day (needs a reservation time to confirm a conflict)
SELECT reservation_date, seating, COUNT(*) AS bookings
FROM reservation
WHERE seating LIKE 'Table %'
GROUP BY reservation_date, seating
HAVING COUNT(*) > 1
ORDER BY reservation_date, seating;

-- 6. Repeat customers and what they spend
SELECT c.full_name,
       COUNT(*)                    AS visits,
       SUM(o.total_bill)           AS total_spent,
       ROUND(AVG(o.total_bill), 2) AS avg_bill
FROM customer c
JOIN reservation r USING (customer_id)
JOIN customer_order o USING (reservation_id)
GROUP BY c.customer_id, c.full_name
HAVING COUNT(*) > 1
ORDER BY total_spent DESC
LIMIT 10;

-- 7. Waiter workload and tip rate
SELECT w.full_name,
       COUNT(*)                                        AS orders_served,
       SUM(o.total_bill)                               AS sales,
       ROUND(100 * SUM(o.tip) / SUM(o.total_bill), 1)  AS tip_pct
FROM waiter w
JOIN customer_order o USING (waiter_id)
GROUP BY w.waiter_id, w.full_name
ORDER BY sales DESC
LIMIT 10;

-- 8. One customer's order history
SELECT c.full_name, r.reservation_date, m.item_name, oi.quantity, oi.unit_price, o.total_bill
FROM customer c
JOIN reservation r USING (customer_id)
JOIN customer_order o USING (reservation_id)
JOIN order_item oi USING (order_id)
JOIN menu_item m USING (item_id)
WHERE c.full_name = 'Grayson Smith'
ORDER BY r.reservation_date, m.item_name;
