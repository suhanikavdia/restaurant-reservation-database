-- Data quality checks. Every query should return 0.

-- 1. Orders whose items do not add up to the bill (only for orders that have items)
SELECT COUNT(*) AS bills_not_matching_items
FROM (
    SELECT o.order_id
    FROM customer_order o
    JOIN order_item oi USING (order_id)
    GROUP BY o.order_id, o.total_bill
    HAVING SUM(oi.quantity * oi.unit_price) <> o.total_bill
) AS mismatched;

-- 2. Reservations without an order
SELECT COUNT(*) AS reservations_without_order
FROM reservation r
LEFT JOIN customer_order o USING (reservation_id)
WHERE o.order_id IS NULL;
