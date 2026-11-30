-- ============================================================
-- 04. JOIN QUERIES
-- ============================================================

-- 1. Броньдардың толық ақпараты
SELECT 
    b.booking_id,
    g.first_name || ' ' || g.last_name AS guest,
    h.name AS hotel,
    h.city,
    r.room_number,
    rt.name AS room_type,
    b.check_in_date,
    b.check_out_date,
    b.status,
    b.total_amount
FROM bookings b
INNER JOIN guests g ON b.guest_id = g.guest_id
INNER JOIN rooms r ON b.room_id = r.room_id
INNER JOIN hotels h ON r.hotel_id = h.hotel_id
INNER JOIN room_types rt ON r.room_type_id = rt.room_type_id
ORDER BY b.check_in_date DESC;

-- 2. Броньдар мен қосымша қызметтер
SELECT 
    b.booking_id,
    g.first_name || ' ' || g.last_name AS guest,
    s.name AS service,
    bs.quantity,
    bs.amount AS service_amount
FROM bookings b
JOIN guests g ON b.guest_id = g.guest_id
LEFT JOIN booking_services bs ON b.booking_id = bs.booking_id
LEFT JOIN services s ON bs.service_id = s.service_id
ORDER BY b.booking_id, s.name;

-- 3. Қызметкерлер мен олардың бөлімдері
SELECT 
    e.first_name || ' ' || e.last_name AS employee,
    e.position,
    d.name AS department,
    h.name AS hotel,
    h.city
FROM employees e
LEFT JOIN departments d ON e.department_id = d.department_id
JOIN hotels h ON e.hotel_id = h.hotel_id
ORDER BY h.name, d.name, e.last_name;

-- 4. Пікірлер (Reviews)
SELECT 
    r.review_id,
    g.first_name || ' ' || g.last_name AS guest,
    h.name AS hotel,
    r.rating,
    r.cleanliness_rating,
    r.service_rating,
    r.comment,
    r.review_date
FROM reviews r
JOIN guests g ON r.guest_id = g.guest_id
JOIN bookings b ON r.booking_id = b.booking_id
JOIN rooms rm ON b.room_id = rm.room_id
JOIN hotels h ON rm.hotel_id = h.hotel_id
ORDER BY r.rating DESC, r.review_date DESC;

-- 5. Housekeeping тапсырмалары
SELECT 
    hk.housekeeping_id,
    h.name AS hotel,
    rm.room_number,
    e.first_name || ' ' || e.last_name AS cleaner,
    hk.cleaning_date,
    hk.status,
    hk.notes
FROM housekeeping hk
JOIN rooms rm ON hk.room_id = rm.room_id
JOIN hotels h ON rm.hotel_id = h.hotel_id
LEFT JOIN employees e ON hk.employee_id = e.employee_id
ORDER BY hk.cleaning_date DESC;

-- 6. Төлемдер
SELECT 
    p.payment_id,
    p.amount,
    p.payment_method,
    p.status,
    p.payment_date,
    g.first_name || ' ' || g.last_name AS guest,
    h.name AS hotel
FROM payments p
JOIN bookings b ON p.booking_id = b.booking_id
JOIN guests g ON b.guest_id = g.guest_id
JOIN rooms r ON b.room_id = r.room_id
JOIN hotels h ON r.hotel_id = h.hotel_id
ORDER BY p.payment_date DESC;