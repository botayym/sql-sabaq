-- ============================================================
-- HOTEL BOOKING MANAGEMENT SYSTEM
-- Case 04: International Hotel Chain Management
-- ============================================================

DROP TABLE IF EXISTS booking_services CASCADE;
DROP TABLE IF EXISTS booking_guests CASCADE;
DROP TABLE IF EXISTS payments CASCADE;
DROP TABLE IF EXISTS reviews CASCADE;
DROP TABLE IF EXISTS housekeeping CASCADE;
DROP TABLE IF EXISTS maintenance CASCADE;
DROP TABLE IF EXISTS bookings CASCADE;
DROP TABLE IF EXISTS rooms CASCADE;
DROP TABLE IF EXISTS room_types CASCADE;
DROP TABLE IF EXISTS services CASCADE;
DROP TABLE IF EXISTS discounts CASCADE;
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS departments CASCADE;
DROP TABLE IF EXISTS guests CASCADE;
DROP TABLE IF EXISTS hotels CASCADE;

CREATE TABLE hotels (
    hotel_id        SERIAL PRIMARY KEY,
    name            VARCHAR(150) NOT NULL,
    address         VARCHAR(255) NOT NULL,
    city            VARCHAR(100) NOT NULL,
    country         VARCHAR(100) NOT NULL,
    star_rating     SMALLINT CHECK (star_rating BETWEEN 1 AND 5),
    phone           VARCHAR(30),
    email           VARCHAR(100),
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE room_types (
    room_type_id    SERIAL PRIMARY KEY,
    name            VARCHAR(50) NOT NULL UNIQUE,
    description     TEXT,
    max_occupancy   SMALLINT NOT NULL CHECK (max_occupancy > 0),
    base_price      DECIMAL(10,2) NOT NULL CHECK (base_price >= 0)
);

CREATE TABLE rooms (
    room_id         SERIAL PRIMARY KEY,
    hotel_id        INT NOT NULL REFERENCES hotels(hotel_id) ON DELETE CASCADE,
    room_type_id    INT NOT NULL REFERENCES room_types(room_type_id),
    room_number     VARCHAR(10) NOT NULL,
    floor           SMALLINT,
    status          VARCHAR(20) DEFAULT 'available'
                    CHECK (status IN ('available', 'occupied', 'maintenance', 'cleaning')),
    UNIQUE (hotel_id, room_number)
);

CREATE TABLE guests (
    guest_id        SERIAL PRIMARY KEY,
    first_name      VARCHAR(50) NOT NULL,
    last_name       VARCHAR(50) NOT NULL,
    email           VARCHAR(100) UNIQUE,
    phone           VARCHAR(30),
    passport_number VARCHAR(50),
    nationality     VARCHAR(50),
    date_of_birth   DATE,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE departments (
    department_id   SERIAL PRIMARY KEY,
    name            VARCHAR(100) NOT NULL,
    hotel_id        INT REFERENCES hotels(hotel_id) ON DELETE SET NULL,
    description     TEXT
);

CREATE TABLE employees (
    employee_id     SERIAL PRIMARY KEY,
    first_name      VARCHAR(50) NOT NULL,
    last_name       VARCHAR(50) NOT NULL,
    department_id   INT REFERENCES departments(department_id),
    hotel_id        INT NOT NULL REFERENCES hotels(hotel_id) ON DELETE CASCADE,
    position        VARCHAR(100),
    hire_date       DATE,
    salary          DECIMAL(10,2),
    email           VARCHAR(100),
    phone           VARCHAR(30)
);

CREATE TABLE discounts (
    discount_id     SERIAL PRIMARY KEY,
    code            VARCHAR(30) UNIQUE NOT NULL,
    description     VARCHAR(255),
    discount_type   VARCHAR(20) CHECK (discount_type IN ('percentage', 'fixed')),
    value           DECIMAL(10,2) NOT NULL CHECK (value > 0),
    valid_from      DATE,
    valid_to        DATE,
    is_active       BOOLEAN DEFAULT TRUE
);

CREATE TABLE bookings (
    booking_id      SERIAL PRIMARY KEY,
    room_id         INT NOT NULL REFERENCES rooms(room_id),
    guest_id        INT NOT NULL REFERENCES guests(guest_id),
    check_in_date   DATE NOT NULL,
    check_out_date  DATE NOT NULL,
    status          VARCHAR(20) DEFAULT 'confirmed'
                    CHECK (status IN ('pending', 'confirmed', 'checked_in', 'checked_out', 'cancelled')),
    total_amount    DECIMAL(12,2),
    booking_date    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    discount_id     INT REFERENCES discounts(discount_id),
    adults          SMALLINT DEFAULT 1,
    children        SMALLINT DEFAULT 0,
    special_requests TEXT,
    CONSTRAINT chk_dates CHECK (check_out_date > check_in_date)
);

CREATE TABLE booking_guests (
    booking_id      INT NOT NULL REFERENCES bookings(booking_id) ON DELETE CASCADE,
    guest_id        INT NOT NULL REFERENCES guests(guest_id) ON DELETE CASCADE,
    is_primary      BOOLEAN DEFAULT FALSE,
    PRIMARY KEY (booking_id, guest_id)
);

CREATE TABLE services (
    service_id      SERIAL PRIMARY KEY,
    name            VARCHAR(100) NOT NULL,
    description     TEXT,
    price           DECIMAL(10,2) NOT NULL CHECK (price >= 0),
    category        VARCHAR(50)
);

CREATE TABLE booking_services (
    booking_service_id SERIAL PRIMARY KEY,
    booking_id      INT NOT NULL REFERENCES bookings(booking_id) ON DELETE CASCADE,
    service_id      INT NOT NULL REFERENCES services(service_id),
    quantity        SMALLINT DEFAULT 1 CHECK (quantity > 0),
    service_date    DATE,
    amount          DECIMAL(10,2),
    notes           TEXT
);

CREATE TABLE payments (
    payment_id      SERIAL PRIMARY KEY,
    booking_id      INT NOT NULL REFERENCES bookings(booking_id) ON DELETE CASCADE,
    amount          DECIMAL(12,2) NOT NULL CHECK (amount > 0),
    payment_date    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    payment_method  VARCHAR(30) CHECK (payment_method IN ('credit_card', 'debit_card', 'cash', 'bank_transfer', 'online')),
    status          VARCHAR(20) DEFAULT 'completed'
                    CHECK (status IN ('pending', 'completed', 'failed', 'refunded')),
    transaction_ref VARCHAR(100)
);

CREATE TABLE housekeeping (
    housekeeping_id SERIAL PRIMARY KEY,
    room_id         INT NOT NULL REFERENCES rooms(room_id),
    employee_id     INT REFERENCES employees(employee_id),
    cleaning_date   DATE NOT NULL,
    status          VARCHAR(20) DEFAULT 'scheduled'
                    CHECK (status IN ('scheduled', 'in_progress', 'completed', 'skipped')),
    notes           TEXT,
    created_at      TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE maintenance (
    maintenance_id  SERIAL PRIMARY KEY,
    room_id         INT NOT NULL REFERENCES rooms(room_id),
    employee_id     INT REFERENCES employees(employee_id),
    issue_description TEXT NOT NULL,
    report_date     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    status          VARCHAR(20) DEFAULT 'reported'
                    CHECK (status IN ('reported', 'in_progress', 'resolved', 'cancelled')),
    resolution_date TIMESTAMP,
    cost            DECIMAL(10,2)
);

CREATE TABLE reviews (
    review_id       SERIAL PRIMARY KEY,
    booking_id      INT NOT NULL REFERENCES bookings(booking_id) ON DELETE CASCADE,
    guest_id        INT NOT NULL REFERENCES guests(guest_id),
    rating          SMALLINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment         TEXT,
    review_date     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    cleanliness_rating SMALLINT CHECK (cleanliness_rating BETWEEN 1 AND 5),
    service_rating  SMALLINT CHECK (service_rating BETWEEN 1 AND 5)
);

CREATE INDEX idx_rooms_hotel ON rooms(hotel_id);
CREATE INDEX idx_rooms_status ON rooms(status);
CREATE INDEX idx_bookings_dates ON bookings(check_in_date, check_out_date);
CREATE INDEX idx_bookings_status ON bookings(status);
CREATE INDEX idx_bookings_guest ON bookings(guest_id);
CREATE INDEX idx_payments_booking ON payments(booking_id);
CREATE INDEX idx_housekeeping_room ON housekeeping(room_id);
CREATE INDEX idx_maintenance_status ON maintenance(status);
