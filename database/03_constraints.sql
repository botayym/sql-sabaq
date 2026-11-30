-- ============================================================
-- ADDITIONAL CONSTRAINTS & BUSINESS RULES + VIEWS
-- ============================================================

ALTER TABLE bookings
    ADD CONSTRAINT chk_amount_positive
    CHECK (status = 'cancelled' OR total_amount IS NULL OR total_amount >= 0);

ALTER TABLE payments
    ADD CONSTRAINT chk_payment_amount CHECK (amount > 0);

-- View: Available rooms
CREATE OR REPLACE VIEW v_available_rooms AS
SELECT 
    r.room_id,
    h.name AS hotel_name,
    h.city,
    h.country,
    r.room_number,
    rt.name AS room_type,
    rt.base_price,
    rt.max_occupancy,
    r.floor,
    r.status
FROM rooms r
JOIN hotels h ON r.hotel_id = h.hotel_id
JOIN room_types rt ON r.room_type_id = rt.room_type_id
WHERE r.status = 'available';

-- View: Current occupancy
CREATE OR REPLACE VIEW v_current_occupancy AS
SELECT 
    h.hotel_id,
    h.name AS hotel_name,
    h.city,
    COUNT(r.room_id) AS total_rooms,
    COUNT(CASE WHEN r.status = 'occupied' THEN 1 END) AS occupied_rooms,
    COUNT(CASE WHEN r.status = 'available' THEN 1 END) AS available_rooms,
    COUNT(CASE WHEN r.status = 'maintenance' THEN 1 END) AS maintenance_rooms,
    ROUND(
        100.0 * COUNT(CASE WHEN r.status = 'occupied' THEN 1 END) / NULLIF(COUNT(r.room_id), 0),
        2
    ) AS occupancy_rate_pct
FROM hotels h
LEFT JOIN rooms r ON h.hotel_id = r.hotel_id
GROUP BY h.hotel_id, h.name, h.city;

-- View: Guest history
CREATE OR REPLACE VIEW v_guest_history AS
SELECT 
    g.guest_id,
    g.first_name || ' ' || g.last_name AS guest_name,
    g.email,
    g.nationality,
    COUNT(b.booking_id) AS total_bookings,
    COUNT(CASE WHEN b.status = 'checked_out' THEN 1 END) AS completed_stays,
    COUNT(CASE WHEN b.status = 'cancelled' THEN 1 END) AS cancelled_bookings,
    SUM(CASE WHEN b.status != 'cancelled' THEN b.total_amount ELSE 0 END) AS total_spent
FROM guests g
LEFT JOIN bookings b ON g.guest_id = b.guest_id
GROUP BY g.guest_id, g.first_name, g.last_name, g.email, g.nationality;

-- View: Revenue by hotel
CREATE OR REPLACE VIEW v_revenue_by_hotel AS
SELECT 
    h.name AS hotel_name,
    h.city,
    COUNT(DISTINCT b.booking_id) AS bookings_count,
    COALESCE(SUM(p.amount) FILTER (WHERE p.status = 'completed'), 0) AS total_revenue,
    COALESCE(AVG(b.total_amount) FILTER (WHERE b.status != 'cancelled'), 0) AS avg_booking_value
FROM hotels h
LEFT JOIN rooms r ON h.hotel_id = r.hotel_id
LEFT JOIN bookings b ON r.room_id = b.room_id
LEFT JOIN payments p ON b.booking_id = p.booking_id
GROUP BY h.hotel_id, h.name, h.city;