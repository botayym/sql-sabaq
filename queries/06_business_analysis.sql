-- ============================================================
-- 06. BUSINESS ANALYSIS
-- Occupancy Rate, Average Stay, Cancellations, Seasonal Revenue
-- ============================================================

-- 1. Occupancy Rate (бөлме толу пайызы)
SELECT 
    h.name AS hotel_name,
    h.city,
    h.country,
    COUNT(r.room_id) AS total_rooms,
    SUM(CASE WHEN r.status = 'occupied' THEN 1 ELSE 0 END) AS occupied_rooms,
    SUM(CASE WHEN r.status = 'available' THEN 1 ELSE 0 END) AS available_rooms,
    ROUND(
        100.0 * SUM(CASE WHEN r.status = 'occupied' THEN 1 ELSE 0 END) 
        / NULLIF(COUNT(r.room_id), 0), 2
    ) AS occupancy_rate_pct
FROM hotels h
JOIN rooms r ON h.hotel_id = r.hotel_id
GROUP BY h.hotel_id, h.name, h.city, h.country
ORDER BY occupancy_rate_pct DESC;

-- 2. Орташа тұру ұзақтығы
SELECT 
    ROUND(AVG(check_out_date - check_in_date), 2) AS avg_nights_all,
    ROUND(AVG(check_out_date - check_in_date) FILTER (WHERE status = 'checked_out'), 2) AS avg_nights_completed
FROM bookings
WHERE status != 'cancelled';

-- 3. Қонақүй бойынша орташа тұру
SELECT 
    h.name AS hotel,
    h.city,
    COUNT(b.booking_id) AS stays,
    ROUND(AVG(b.check_out_date - b.check_in_date), 2) AS avg_nights
FROM bookings b
JOIN rooms r ON b.room_id = r.room_id
JOIN hotels h ON r.hotel_id = h.hotel_id
WHERE b.status IN ('checked_out', 'checked_in', 'confirmed')
GROUP BY h.hotel_id, h.name, h.city
ORDER BY avg_nights DESC;

-- 4. Бас тартылған броньдар
SELECT 
    COUNT(*) FILTER (WHERE status = 'cancelled') AS cancelled_count,
    COUNT(*) AS total_bookings,
    ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'cancelled') / COUNT(*), 2) AS cancellation_rate_pct
FROM bookings;

-- 5. Бас тартылған броньдардың толық тізімі
SELECT 
    b.booking_id,
    g.first_name || ' ' || g.last_name AS guest,
    h.name AS hotel,
    b.check_in_date,
    b.check_out_date,
    b.total_amount,
    b.booking_date
FROM bookings b
JOIN guests g ON b.guest_id = g.guest_id
JOIN rooms r ON b.room_id = r.room_id
JOIN hotels h ON r.hotel_id = h.hotel_id
WHERE b.status = 'cancelled'
ORDER BY b.booking_date;

-- 6. Маусымдық / айлық табыс
SELECT 
    TO_CHAR(p.payment_date, 'YYYY-MM') AS month,
    COUNT(DISTINCT p.payment_id) AS payments,
    ROUND(SUM(p.amount) FILTER (WHERE p.status = 'completed'), 2) AS completed_revenue,
    ROUND(SUM(p.amount) FILTER (WHERE p.status = 'pending'), 2) AS pending_revenue,
    ROUND(SUM(p.amount) FILTER (WHERE p.status = 'refunded'), 2) AS refunded_amount
FROM payments p
GROUP BY TO_CHAR(p.payment_date, 'YYYY-MM')
ORDER BY month;

-- 7. Қонақүй бойынша табыс
SELECT 
    h.name,
    h.city,
    COUNT(DISTINCT b.booking_id) AS bookings,
    ROUND(SUM(p.amount) FILTER (WHERE p.status = 'completed'), 2) AS revenue
FROM hotels h
JOIN rooms r ON h.hotel_id = r.hotel_id
JOIN bookings b ON r.room_id = b.room_id
LEFT JOIN payments p ON b.booking_id = p.booking_id
GROUP BY h.hotel_id, h.name, h.city
ORDER BY revenue DESC NULLS LAST;