-- ============================================================
-- 02. FILTERING QUERIES
-- ============================================================

-- 1. Almaty-дағы бос бөлмелер (бағасы $150-ден төмен)
SELECT h.name AS hotel, r.room_number, rt.name AS type, rt.base_price
FROM rooms r
JOIN hotels h ON r.hotel_id = h.hotel_id
JOIN room_types rt ON r.room_type_id = rt.room_type_id
WHERE h.city = 'Almaty'
  AND r.status = 'available'
  AND rt.base_price < 150
ORDER BY rt.base_price;

-- 2. 2026 жылдың қараша айында жасалған броньдар
SELECT b.booking_id, g.first_name || ' ' || g.last_name AS guest,
       b.check_in_date, b.check_out_date, b.status, b.total_amount
FROM bookings b
JOIN guests g ON b.guest_id = g.guest_id
WHERE b.booking_date BETWEEN '2026-11-01' AND '2026-11-30'
ORDER BY b.booking_date;

-- 3. Аты A немесе S әрпінен басталатын қонақтар
SELECT first_name, last_name, email, nationality
FROM guests
WHERE last_name LIKE 'A%' OR last_name LIKE 'S%'
ORDER BY last_name;

-- 4. $500-ден жоғары confirmed немесе checked-in броньдар
SELECT booking_id, guest_id, check_in_date, check_out_date, total_amount, status
FROM bookings
WHERE total_amount > 500
  AND status IN ('confirmed', 'checked_in')
ORDER BY total_amount DESC;

-- 5. Maintenance немесе cleaning статусындағы бөлмелер
SELECT h.name AS hotel, r.room_number, r.status, rt.name AS room_type
FROM rooms r
JOIN hotels h ON r.hotel_id = h.hotel_id
JOIN room_types rt ON r.room_type_id = rt.room_type_id
WHERE r.status IN ('maintenance', 'cleaning')
ORDER BY h.name, r.room_number;

-- 6. Spa немесе food категориясындағы қызметтер ($60-тан төмен)
SELECT name, category, price, description
FROM services
WHERE category IN ('spa', 'food') AND price < 60
ORDER BY category, price;