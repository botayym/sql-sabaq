-- ============================================================
-- 05. CASE, UPDATE, DELETE
-- ============================================================

-- 1. Тұру ұзақтығы бойынша категориялау
SELECT 
    booking_id,
    check_in_date,
    check_out_date,
    (check_out_date - check_in_date) AS nights,
    CASE 
        WHEN (check_out_date - check_in_date) = 1 THEN 'One night'
        WHEN (check_out_date - check_in_date) BETWEEN 2 AND 3 THEN 'Short stay'
        WHEN (check_out_date - check_in_date) BETWEEN 4 AND 7 THEN 'Week stay'
        ELSE 'Long stay'
    END AS stay_category,
    total_amount
FROM bookings
WHERE status != 'cancelled'
ORDER BY nights DESC;

-- 2. Пікір рейтингтері
SELECT 
    review_id,
    rating,
    CASE rating
        WHEN 5 THEN 'Excellent'
        WHEN 4 THEN 'Good'
        WHEN 3 THEN 'Average'
        WHEN 2 THEN 'Poor'
        ELSE 'Very Poor'
    END AS rating_label,
    comment
FROM reviews
ORDER BY rating DESC;

-- 3. Жеңілдік сипаттамасы
SELECT 
    code,
    discount_type,
    value,
    CASE 
        WHEN discount_type = 'percentage' THEN value || '% off'
        ELSE '$' || value || ' fixed discount'
    END AS discount_description,
    CASE WHEN is_active THEN 'Active' ELSE 'Inactive' END AS status
FROM discounts;

-- 4. UPDATE мысалы (бөлме статусын өзгерту)
UPDATE rooms
SET status = 'available'
WHERE room_id = 5 AND status = 'cleaning';

-- 5. UPDATE мысалы (жеңілдік қосу)
UPDATE bookings
SET discount_id = (SELECT discount_id FROM discounts WHERE code = 'WELCOME10')
WHERE booking_id = 7 AND discount_id IS NULL;

-- 6. UPDATE мысалы (maintenance статусын өзгерту)
UPDATE maintenance
SET status = 'resolved',
    resolution_date = CURRENT_TIMESTAMP,
    cost = 75.00
WHERE maintenance_id = 3 AND status = 'reported';

-- Ескерту: DELETE мысалдары деректерді сақтау үшін комментарийге алынған
-- DELETE FROM bookings WHERE booking_id = 12 AND status = 'cancelled';