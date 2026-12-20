
CREATE DATABASE IF NOT EXISTS airline_db;
USE airline_db;

-- Table creation
CREATE TABLE IF NOT EXISTS seats (
    seat_id INT PRIMARY KEY,
    flight_id INT,
    seat_no VARCHAR(10),
    status VARCHAR(20)
);

CREATE TABLE IF NOT EXISTS bookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    passenger_name VARCHAR(50),
    flight_id INT,
    seat_id INT,
    fare DECIMAL(10,2),
    booking_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (seat_id) REFERENCES seats(seat_id)
);

-- Sample records
INSERT IGNORE INTO seats VALUES
(1, 101, 'A1', 'AVAILABLE'),
(2, 101, 'A2', 'AVAILABLE'),
(3, 101, 'A3', 'AVAILABLE'),
(4, 102, 'B1', 'AVAILABLE');

-- Task 1: Booking transaction

DELIMITER //

CREATE PROCEDURE book_seat(
    IN p_passenger VARCHAR(50),
    IN p_flight INT,
    IN p_seat INT,
    IN p_fare DECIMAL(10,2)
)
BEGIN
    DECLARE v_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT status INTO v_status
    FROM seats
    WHERE seat_id = p_seat
    AND flight_id = p_flight
    FOR UPDATE;

    IF v_status <> 'AVAILABLE' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Seat is already booked';
    END IF;

    UPDATE seats
    SET status = 'BOOKED'
    WHERE seat_id = p_seat;

    INSERT INTO bookings
    (passenger_name, flight_id, seat_id, fare)
    VALUES
    (p_passenger, p_flight, p_seat, p_fare);

    COMMIT;
END //

DELIMITER ;

CALL book_seat('Arun', 101, 1, 4500.00);

SELECT * FROM seats;

SELECT * FROM bookings;


-- Task 2: Simultaneous booking demonstration

-- Session 1

SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;

START TRANSACTION;

SELECT status FROM seats
WHERE seat_id = 2
FOR UPDATE;

UPDATE seats
SET status = 'BOOKED'
WHERE seat_id = 2;

INSERT INTO bookings
(passenger_name, flight_id, seat_id, fare)
VALUES
('Priya', 101, 2, 5000.00);

-- Keep the transaction open until Session 2 tries booking

COMMIT;


-- Session 2

SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;

START TRANSACTION;

SELECT status FROM seats
WHERE seat_id = 2
FOR UPDATE;

-- After Session 1 commits, this returns BOOKED.
-- The second customer must not insert another booking.

ROLLBACK;


-- SERIALIZABLE isolation demonstration

-- Session 1

SET SESSION TRANSACTION ISOLATION LEVEL SERIALIZABLE;

START TRANSACTION;

SELECT status FROM seats
WHERE seat_id = 3
FOR UPDATE;

UPDATE seats
SET status = 'BOOKED'
WHERE seat_id = 3;

INSERT INTO bookings
(passenger_name, flight_id, seat_id, fare)
VALUES
('Kumar', 101, 3, 5500.00);

COMMIT;


-- Session 2

SET SESSION TRANSACTION ISOLATION LEVEL SERIALIZABLE;

START TRANSACTION;

SELECT status FROM seats
WHERE seat_id = 3
FOR UPDATE;

-- The seat is already booked.

ROLLBACK;

-- Final booking details
SELECT * FROM bookings;

SELECT * FROM seats;
