-- ============================================================
-- ANALYTICS QUERIES
-- ============================================================

-- Average length of stay
SELECT 
    ROUND(AVG(check_out_date - check_in_date), 1) AS avg_nights
FROM bookings
WHERE status IN ('checked_out', 'checked_in', 'confirmed');

-- Cancellation rate
SELECT 
    COUNT(*) FILTER (WHERE status = 'cancelled') AS cancelled,
    COUNT(*) AS total,
    ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'cancelled') / COUNT(*), 2) AS cancel_rate_pct
FROM bookings;

-- Revenue by month
SELECT 
    TO_CHAR(p.payment_date, 'YYYY-MM') AS month,
    SUM(p.amount) AS revenue
FROM payments p
WHERE p.status = 'completed'
GROUP BY TO_CHAR(p.payment_date, 'YYYY-MM')
ORDER BY month;

-- Top guests by bookings
SELECT 
    g.first_name || ' ' || g.last_name AS guest,
    COUNT(b.booking_id) AS bookings_count,
    SUM(b.total_amount) AS total_spent
FROM guests g
JOIN bookings b ON g.guest_id = b.guest_id
WHERE b.status != 'cancelled'
GROUP BY g.guest_id, g.first_name, g.last_name
ORDER BY bookings_count DESC
LIMIT 5;

-- Room type popularity
SELECT 
    rt.name AS room_type,
    rt.base_price,
    COUNT(b.booking_id) AS times_booked,
    ROUND(AVG(b.total_amount), 2) AS avg_booking_amount
FROM room_types rt
LEFT JOIN rooms r ON rt.room_type_id = r.room_type_id
LEFT JOIN bookings b ON r.room_id = b.room_id AND b.status != 'cancelled'
GROUP BY rt.room_type_id, rt.name, rt.base_price
ORDER BY times_booked DESC;

-- Housekeeping status summary
SELECT status, COUNT(*) AS count
FROM housekeeping
GROUP BY status;

-- Open maintenance issues
SELECT 
    m.maintenance_id,
    r.room_number,
    h.name AS hotel,
    m.issue_description,
    m.status,
    m.report_date
FROM maintenance m
JOIN rooms r ON m.room_id = r.room_id
JOIN hotels h ON r.hotel_id = h.hotel_id
WHERE m.status IN ('reported', 'in_progress')
ORDER BY m.report_date;

-- Average ratings
SELECT 
    ROUND(AVG(rating), 2) AS avg_overall,
    ROUND(AVG(cleanliness_rating), 2) AS avg_cleanliness,
    ROUND(AVG(service_rating), 2) AS avg_service
FROM reviews;
