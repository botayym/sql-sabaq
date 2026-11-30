-- ============================================================
-- 01. BASIC QUERIES
-- ============================================================

-- 1. Барлық қонақүйлер
SELECT hotel_id, name, city, country, star_rating
FROM hotels
ORDER BY star_rating DESC, name;

-- 2. Бөлме түрлері мен бағалары
SELECT name, max_occupancy, base_price, description
FROM room_types
ORDER BY base_price;

-- 3. Қазақстандық қонақтар
SELECT guest_id, first_name, last_name, email, phone
FROM guests
WHERE nationality = 'Kazakh'
ORDER BY last_name;

-- 4. Grand Almaty Plaza қызметкерлері
SELECT e.first_name, e.last_name, e.position, d.name AS department
FROM employees e
JOIN departments d ON e.department_id = d.department_id
WHERE e.hotel_id = 1
ORDER BY d.name, e.last_name;

-- 5. Бөлме статустары бойынша санақ
SELECT status, COUNT(*) AS room_count
FROM rooms
GROUP BY status
ORDER BY room_count DESC;

-- 6. Белсенді жеңілдіктер
SELECT code, description, discount_type, value, valid_from, valid_to
FROM discounts
WHERE is_active = TRUE
ORDER BY value DESC;