
USE airline_db;

-- Sample records for ranking report

INSERT IGNORE INTO seats VALUES
(5, 101, 'A4', 'BOOKED'),
(6, 101, 'A5', 'BOOKED'),
(7, 102, 'B2', 'BOOKED'),
(8, 102, 'B3', 'BOOKED');

INSERT IGNORE INTO bookings
(booking_id, passenger_name, flight_id, seat_id, fare)
VALUES
(101, 'Ravi', 101, 5, 6000.00),
(102, 'Divya', 101, 6, 5000.00),
(103, 'Manoj', 102, 7, 4500.00),
(104, 'Kavya', 102, 8, 4500.00);


-- Task 3: Ranking passengers by fare

SELECT
    passenger_name,
    flight_id,
    fare,

    RANK() OVER(
        PARTITION BY flight_id
        ORDER BY fare DESC
    ) AS fare_rank,

    DENSE_RANK() OVER(
        PARTITION BY flight_id
        ORDER BY fare DESC
    ) AS dense_fare_rank

FROM bookings
ORDER BY flight_id, fare DESC;


-- Task 4: CTE with running total of revenue

WITH passenger_revenue AS
(
    SELECT
        passenger_name,
        flight_id,
        fare,

        RANK() OVER(
            PARTITION BY flight_id
            ORDER BY fare DESC
        ) AS fare_rank,

        SUM(fare) OVER(
            PARTITION BY flight_id
            ORDER BY fare DESC
            ROWS BETWEEN UNBOUNDED PRECEDING
            AND CURRENT ROW
        ) AS running_total

    FROM bookings
)

SELECT
    passenger_name,
    flight_id,
    fare,
    fare_rank,
    running_total
FROM passenger_revenue
ORDER BY flight_id, fare DESC;
