-- ============================================================
-- BASIC QUERIES
-- ============================================================

-- Available rooms
SELECT * FROM v_available_rooms;

-- Occupancy rate by hotel
SELECT * FROM v_current_occupancy
ORDER BY occupancy_rate_pct DESC;

-- Hotels in Almaty
SELECT name, star_rating, address
FROM hotels
WHERE city = 'Almaty';

-- Hotels with 4+ stars
SELECT name, city, country, star_rating
FROM hotels
WHERE star_rating >= 4
ORDER BY star_rating DESC;

-- Most expensive room types
SELECT name, base_price, max_occupancy
FROM room_types
ORDER BY base_price DESC;

-- Currently checked-in bookings
SELECT b.booking_id, g.first_name, g.last_name, r.room_number, h.name AS hotel
FROM bookings b
JOIN guests g ON b.guest_id = g.guest_id
JOIN rooms r ON b.room_id = r.room_id
JOIN hotels h ON r.hotel_id = h.hotel_id
WHERE b.status = 'checked_in';

-- Bookings in November 2026
SELECT booking_id, check_in_date, check_out_date, total_amount, status
FROM bookings
WHERE check_in_date BETWEEN '2026-11-01' AND '2026-11-30';

-- Bookings with discount
SELECT b.booking_id, d.code, d.value, d.discount_type, b.total_amount
FROM bookings b
JOIN discounts d ON b.discount_id = d.discount_id
WHERE b.discount_id IS NOT NULL;

-- Guest history
SELECT * FROM v_guest_history
ORDER BY total_spent DESC;

-- Revenue by hotel
SELECT * FROM v_revenue_by_hotel
ORDER BY total_revenue DESC;
