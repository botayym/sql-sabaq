-- ============================================================
-- 03. AGGREGATION QUERIES
-- ============================================================

-- 1. Әр қонақүйдегі бөлме саны
SELECT h.name AS hotel, h.city, COUNT(r.room_id) AS total_rooms
FROM hotels h
LEFT JOIN rooms r ON h.hotel_id = r.hotel_id
GROUP BY h.hotel_id, h.name, h.city
ORDER BY total_rooms DESC;

-- 2. Статус бойынша орташа бронь құны
SELECT status,
       COUNT(*) AS bookings_count,
       ROUND(AVG(total_amount), 2) AS avg_amount,
       ROUND(SUM(total_amount), 2) AS total_amount
FROM bookings
GROUP BY status
ORDER BY total_amount DESC;

-- 3. Occupancy Rate (бөлме толу пайызы)
SELECT 
    h.name AS hotel,
    h.city,
    COUNT(r.room_id) AS total_rooms,
    COUNT(CASE WHEN r.status = 'occupied' THEN 1 END) AS occupied,
    ROUND(
        100.0 * COUNT(CASE WHEN r.status = 'occupied' THEN 1 END) 
        / NULLIF(COUNT(r.room_id), 0), 2
    ) AS occupancy_rate_pct
FROM hotels h
JOIN rooms r ON h.hotel_id = r.hotel_id
GROUP BY h.hotel_id, h.name, h.city
ORDER BY occupancy_rate_pct DESC;

-- 4. Қонақүй бойынша табыс
SELECT h.name AS hotel,
       COUNT(p.payment_id) AS payments_count,
       ROUND(SUM(p.amount), 2) AS total_revenue
FROM payments p
JOIN bookings b ON p.booking_id = b.booking_id
JOIN rooms r ON b.room_id = r.room_id
JOIN hotels h ON r.hotel_id = h.hotel_id
WHERE p.status = 'completed'
GROUP BY h.hotel_id, h.name
ORDER BY total_revenue DESC;

-- 5. Бөлме түрі бойынша орташа тұру ұзақтығы
SELECT rt.name AS room_type,
       COUNT(b.booking_id) AS stays,
       ROUND(AVG(b.check_out_date - b.check_in_date), 1) AS avg_nights
FROM bookings b
JOIN rooms r ON b.room_id = r.room_id
JOIN room_types rt ON r.room_type_id = rt.room_type_id
WHERE b.status IN ('checked_out', 'checked_in', 'confirmed')
GROUP BY rt.name
HAVING COUNT(b.booking_id) >= 1
ORDER BY avg_nights DESC;

-- 6. Ұлты бойынша қонақ саны
SELECT nationality, COUNT(*) AS guest_count
FROM guests
GROUP BY nationality
ORDER BY guest_count DESC;