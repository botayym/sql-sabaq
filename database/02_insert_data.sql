-- ============================================================
-- SAMPLE DATA for Hotel Booking Management System
-- ============================================================

INSERT INTO hotels (name, address, city, country, star_rating, phone, email) VALUES
('Grand Almaty Plaza', 'Abay Ave 150', 'Almaty', 'Kazakhstan', 5, '+7-727-123-4567', 'info@grandalmaty.kz'),
('Astana Sky Hotel', 'Kabanbay Batyr 40', 'Astana', 'Kazakhstan', 4, '+7-717-234-5678', 'reservations@astansky.kz'),
('Istanbul Bosphorus Grand', 'Karaköy Meydanı 12', 'Istanbul', 'Turkey', 5, '+90-212-345-6789', 'info@bosphorusgrand.com'),
('Dubai Marina Pearl', 'Marina Walk 88', 'Dubai', 'UAE', 5, '+971-4-123-4567', 'book@marinapearl.ae'),
('Berlin Central Suites', 'Friedrichstraße 100', 'Berlin', 'Germany', 4, '+49-30-987-6543', 'hello@berlincentral.de');

INSERT INTO room_types (name, description, max_occupancy, base_price) VALUES
('Standard', 'Comfortable room with city view, 25m²', 2, 85.00),
('Deluxe', 'Spacious room with balcony, 35m²', 3, 130.00),
('Suite', 'Luxury suite with living area, 55m²', 4, 220.00),
('Presidential', 'Exclusive top-floor suite with panoramic view', 6, 450.00),
('Family', 'Connecting rooms ideal for families', 5, 180.00);

INSERT INTO rooms (hotel_id, room_type_id, room_number, floor, status) VALUES
(1, 1, '101', 1, 'available'), (1, 1, '102', 1, 'occupied'), (1, 1, '103', 1, 'available'),
(1, 2, '201', 2, 'available'), (1, 2, '202', 2, 'cleaning'), (1, 2, '203', 2, 'occupied'),
(1, 3, '301', 3, 'available'), (1, 3, '302', 3, 'available'), (1, 4, '501', 5, 'available'),
(1, 5, '401', 4, 'occupied'),
(2, 1, '110', 1, 'available'), (2, 1, '111', 1, 'available'), (2, 2, '210', 2, 'occupied'),
(2, 2, '211', 2, 'available'), (2, 3, '310', 3, 'available'), (2, 3, '311', 3, 'maintenance'),
(3, 1, 'A01', 1, 'available'), (3, 2, 'B01', 2, 'occupied'), (3, 2, 'B02', 2, 'available'),
(3, 3, 'C01', 3, 'available'), (3, 4, 'P01', 8, 'available'),
(4, 1, '1201', 12, 'available'), (4, 2, '1501', 15, 'occupied'), (4, 3, '1801', 18, 'available'),
(4, 4, '2501', 25, 'available'), (4, 5, '1601', 16, 'available'),
(5, 1, '10', 1, 'available'), (5, 1, '11', 1, 'cleaning'), (5, 2, '20', 2, 'available'),
(5, 3, '30', 3, 'occupied');

INSERT INTO guests (first_name, last_name, email, phone, passport_number, nationality, date_of_birth) VALUES
('Akbota', 'Aitzhan', 'akbota.aitzhan@email.kz', '+7-700-111-2233', 'N12345678', 'Kazakh', '1998-05-12'),
('Arman', 'Suleimenov', 'arman.s@mail.kz', '+7-701-222-3344', 'N87654321', 'Kazakh', '1995-08-20'),
('Elena', 'Petrova', 'elena.p@gmail.com', '+7-702-333-4455', 'P99887766', 'Russian', '1990-03-15'),
('John', 'Smith', 'john.smith@email.com', '+1-555-0101', 'US11223344', 'American', '1985-11-30'),
('Ayşe', 'Yılmaz', 'ayse.y@email.tr', '+90-532-111-2233', 'TR55667788', 'Turkish', '1992-07-08'),
('Fatima', 'Al-Mansoori', 'fatima.am@email.ae', '+971-50-123-4567', 'AE99887766', 'Emirati', '1988-01-25'),
('Hans', 'Müller', 'hans.m@email.de', '+49-170-1234567', 'DE44556677', 'German', '1979-09-14'),
('Sara', 'Kim', 'sara.kim@email.kr', '+82-10-9876-5432', 'KR33445566', 'Korean', '1996-12-03'),
('Carlos', 'Garcia', 'carlos.g@email.es', '+34-600-112233', 'ES77889900', 'Spanish', '1983-04-18'),
('Aigerim', 'Nurpeisova', 'aigerim.n@mail.kz', '+7-777-555-6677', 'N55443322', 'Kazakh', '2000-02-28');

INSERT INTO departments (name, hotel_id, description) VALUES
('Reception', 1, 'Front desk and guest services'),
('Housekeeping', 1, 'Room cleaning and maintenance of cleanliness'),
('Maintenance', 1, 'Technical repairs and facility upkeep'),
('Food & Beverage', 1, 'Restaurant and room service'),
('Reception', 2, 'Front desk'),
('Housekeeping', 2, 'Cleaning services'),
('Reception', 3, 'Front desk'),
('Housekeeping', 3, 'Cleaning'),
('Reception', 4, 'Front desk'),
('Maintenance', 4, 'Technical'),
('Reception', 5, 'Front desk'),
('Housekeeping', 5, 'Cleaning');

INSERT INTO employees (first_name, last_name, department_id, hotel_id, position, hire_date, salary, email) VALUES
('Dana', 'Kenzhebaeva', 1, 1, 'Reception Manager', '2021-03-15', 450000, 'dana.k@grandalmaty.kz'),
('Erlan', 'Tulegenov', 2, 1, 'Head Housekeeper', '2020-06-01', 380000, 'erlan.t@grandalmaty.kz'),
('Bekzat', 'Omarov', 3, 1, 'Maintenance Technician', '2022-01-10', 320000, 'bekzat.o@grandalmaty.kz'),
('Nurgul', 'Sarsenova', 1, 1, 'Receptionist', '2023-05-20', 280000, 'nurgul.s@grandalmaty.kz'),
('Marat', 'Iskakov', 5, 2, 'Receptionist', '2022-09-12', 260000, 'marat.i@astansky.kz'),
('Gulnara', 'Abayeva', 6, 2, 'Housekeeper', '2021-11-05', 240000, 'gulnara.a@astansky.kz'),
('Mehmet', 'Demir', 7, 3, 'Front Desk Manager', '2019-04-18', 8500, 'mehmet.d@bosphorusgrand.com'),
('Layla', 'Hassan', 9, 4, 'Guest Relations', '2020-08-22', 12000, 'layla.h@marinapearl.ae'),
('Anna', 'Schmidt', 11, 5, 'Receptionist', '2021-02-14', 3200, 'anna.s@berlincentral.de'),
('Timur', 'Rahimov', 2, 1, 'Housekeeper', '2023-01-15', 250000, 'timur.r@grandalmaty.kz');

INSERT INTO discounts (code, description, discount_type, value, valid_from, valid_to, is_active) VALUES
('WELCOME10', 'Welcome discount for first-time guests', 'percentage', 10.00, '2025-01-01', '2026-12-31', TRUE),
('SUMMER25', 'Summer season promotion', 'percentage', 25.00, '2026-06-01', '2026-08-31', TRUE),
('LONGSTAY', 'Discount for stays longer than 7 nights', 'percentage', 15.00, '2025-01-01', '2026-12-31', TRUE),
('CORP15', 'Corporate client discount', 'percentage', 15.00, '2025-01-01', '2026-12-31', TRUE),
('FIXED50', 'Fixed $50 off for early booking', 'fixed', 50.00, '2026-01-01', '2026-12-31', TRUE);

INSERT INTO bookings (room_id, guest_id, check_in_date, check_out_date, status, total_amount, booking_date, discount_id, adults, children) VALUES
(2, 1, '2026-09-10', '2026-09-15', 'checked_out', 425.00, '2026-08-20', 1, 1, 0),
(6, 3, '2026-08-01', '2026-08-05', 'checked_out', 520.00, '2026-07-15', NULL, 2, 0),
(13, 5, '2026-07-20', '2026-07-25', 'checked_out', 650.00, '2026-06-30', 2, 2, 1),
(3, 2, '2026-11-10', '2026-11-18', 'checked_in', 680.00, '2026-10-25', NULL, 1, 0),
(10, 4, '2026-11-12', '2026-11-16', 'checked_in', 520.00, '2026-11-01', 3, 2, 0),
(15, 6, '2026-11-08', '2026-11-20', 'checked_in', 2640.00, '2026-10-15', NULL, 2, 2),
(1, 7, '2026-12-01', '2026-12-05', 'confirmed', 340.00, '2026-11-05', 1, 1, 0),
(7, 8, '2026-12-10', '2026-12-15', 'confirmed', 1100.00, '2026-11-08', NULL, 2, 0),
(18, 9, '2026-11-25', '2026-11-30', 'confirmed', 1100.00, '2026-11-10', 4, 2, 1),
(20, 10, '2026-12-20', '2026-12-27', 'confirmed', 1260.00, '2026-11-12', NULL, 2, 2),
(4, 1, '2026-10-05', '2026-10-08', 'cancelled', 390.00, '2026-09-20', NULL, 1, 0),
(11, 3, '2026-09-15', '2026-09-18', 'cancelled', 390.00, '2026-08-25', 1, 2, 0);

INSERT INTO booking_guests (booking_id, guest_id, is_primary) VALUES
(1, 1, TRUE), (2, 3, TRUE), (3, 5, TRUE), (4, 2, TRUE),
(5, 4, TRUE), (6, 6, TRUE), (7, 7, TRUE), (8, 8, TRUE),
(9, 9, TRUE), (10, 10, TRUE), (11, 1, TRUE), (12, 3, TRUE);

INSERT INTO services (name, description, price, category) VALUES
('Airport Transfer', 'Private car transfer to/from airport', 45.00, 'transport'),
('Spa Massage', '60-minute full body massage', 80.00, 'spa'),
('Laundry Service', 'Express laundry and ironing', 25.00, 'laundry'),
('Breakfast Buffet', 'International breakfast buffet', 25.00, 'food'),
('Late Checkout', 'Checkout until 16:00', 40.00, 'other'),
('Room Service Dinner', '3-course dinner delivered to room', 55.00, 'food'),
('City Tour', 'Half-day guided city tour', 70.00, 'experience'),
('Baby Crib', 'Baby crib rental', 15.00, 'other');

INSERT INTO booking_services (booking_id, service_id, quantity, service_date, amount) VALUES
(1, 1, 1, '2026-09-10', 45.00),
(1, 4, 5, '2026-09-10', 125.00),
(2, 2, 1, '2026-08-02', 80.00),
(3, 1, 2, '2026-07-20', 90.00),
(4, 3, 2, '2026-11-12', 50.00),
(5, 6, 2, '2026-11-13', 110.00),
(6, 4, 10, '2026-11-08', 250.00),
(6, 2, 2, '2026-11-10', 160.00),
(8, 7, 2, '2026-12-12', 140.00);

INSERT INTO payments (booking_id, amount, payment_date, payment_method, status, transaction_ref) VALUES
(1, 425.00, '2026-09-10 14:30:00', 'credit_card', 'completed', 'TXN-ALM-001'),
(2, 520.00, '2026-08-01 11:00:00', 'cash', 'completed', 'TXN-ALM-002'),
(3, 650.00, '2026-07-20 16:45:00', 'credit_card', 'completed', 'TXN-IST-001'),
(4, 340.00, '2026-11-10 09:15:00', 'debit_card', 'completed', 'TXN-ALM-003'),
(4, 340.00, '2026-11-15 10:00:00', 'credit_card', 'completed', 'TXN-ALM-004'),
(5, 520.00, '2026-11-12 12:00:00', 'online', 'completed', 'TXN-AST-001'),
(6, 1320.00, '2026-11-08 15:30:00', 'credit_card', 'completed', 'TXN-DXB-001'),
(6, 1320.00, '2026-11-15 11:00:00', 'credit_card', 'pending', 'TXN-DXB-002'),
(7, 340.00, '2026-11-05 18:00:00', 'bank_transfer', 'completed', 'TXN-ALM-005'),
(11, 100.00, '2026-09-20 10:00:00', 'credit_card', 'refunded', 'TXN-ALM-006');

INSERT INTO housekeeping (room_id, employee_id, cleaning_date, status, notes) VALUES
(1, 2, '2026-11-14', 'completed', 'Standard cleaning'),
(2, 10, '2026-11-15', 'completed', 'Deep clean after checkout'),
(3, 2, '2026-11-15', 'in_progress', 'Guest still checked in - light clean'),
(5, 10, '2026-11-14', 'completed', 'Post-cleaning inspection OK'),
(11, 6, '2026-11-13', 'completed', NULL),
(14, 6, '2026-11-15', 'scheduled', 'Ready for next guest'),
(16, NULL, '2026-11-16', 'scheduled', 'Routine'),
(19, 9, '2026-11-14', 'completed', 'Extra towels requested');

INSERT INTO maintenance (room_id, employee_id, issue_description, report_date, status, resolution_date, cost) VALUES
(12, 3, 'Air conditioner not cooling properly', '2026-11-01 09:30:00', 'resolved', '2026-11-02 16:00:00', 150.00),
(9, 3, 'Leaking faucet in bathroom', '2026-11-10 14:00:00', 'in_progress', NULL, NULL),
(17, NULL, 'TV remote not working', '2026-11-12 11:20:00', 'reported', NULL, NULL),
(5, 3, 'Broken lamp in bedroom', '2026-10-28 18:00:00', 'resolved', '2026-10-29 10:30:00', 45.00);

INSERT INTO reviews (booking_id, guest_id, rating, comment, review_date, cleanliness_rating, service_rating) VALUES
(1, 1, 5, 'Excellent stay! Clean rooms and friendly staff in Almaty.', '2026-09-16 10:00:00', 5, 5),
(2, 3, 4, 'Good location, but breakfast could be better.', '2026-08-06 12:30:00', 4, 4),
(3, 5, 5, 'Amazing view of the Bosphorus. Highly recommend!', '2026-07-26 09:15:00', 5, 5),
(4, 2, 4, 'Comfortable room, quick check-in process.', '2026-11-12 20:00:00', 4, 5);
