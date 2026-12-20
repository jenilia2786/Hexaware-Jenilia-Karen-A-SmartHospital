
CREATE DATABASE IF NOT EXISTS logistics_db;
USE logistics_db;

-- Table creation

CREATE TABLE IF NOT EXISTS hubs (
    hub_id INT PRIMARY KEY,
    hub_name VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS carriers (
    carrier_id INT PRIMARY KEY,
    carrier_name VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100)
);

CREATE TABLE IF NOT EXISTS employees (
    employee_id INT PRIMARY KEY,
    employee_name VARCHAR(100),
    supervisor_id INT
);

CREATE TABLE IF NOT EXISTS shipments (
    shipment_id INT PRIMARY KEY,
    customer_id INT,
    carrier_id INT,
    origin_hub_id INT,
    destination_hub_id INT,
    employee_id INT,
    shipping_cost DECIMAL(10,2),
    ship_date DATE,
    expected_delivery DATE,
    actual_delivery DATE
);

CREATE TABLE IF NOT EXISTS delivery_events (
    event_id INT PRIMARY KEY,
    shipment_id INT,
    event_type VARCHAR(100),
    event_time DATETIME
);


-- Task 1: Business questions using joins

-- Query 1: Shipments delayed by more than two days with carrier names

SELECT s.shipment_id, c.carrier_name,
       s.expected_delivery, s.actual_delivery
FROM shipments s
INNER JOIN carriers c
ON s.carrier_id = c.carrier_id
WHERE DATEDIFF(s.actual_delivery, s.expected_delivery) > 2;


-- Query 2: Hubs with no outbound shipments

SELECT h.hub_id, h.hub_name
FROM hubs h
LEFT JOIN shipments s
ON h.hub_id = s.origin_hub_id
WHERE s.shipment_id IS NULL;


-- Query 3: Employees and their supervisors

SELECT e.employee_name AS employee,
       m.employee_name AS supervisor
FROM employees e
INNER JOIN employees m
ON e.supervisor_id = m.employee_id;


-- Query 4: Shipment details with customer and carrier names

SELECT s.shipment_id, cu.customer_name,
       ca.carrier_name, s.shipping_cost
FROM shipments s
INNER JOIN customers cu
ON s.customer_id = cu.customer_id
INNER JOIN carriers ca
ON s.carrier_id = ca.carrier_id;


-- Query 5: All hubs and their outbound shipment details

SELECT h.hub_name, s.shipment_id, s.ship_date
FROM hubs h
LEFT JOIN shipments s
ON h.hub_id = s.origin_hub_id;


-- Query 6: All hubs and shipments using FULL OUTER JOIN

SELECT h.hub_id, h.hub_name, s.shipment_id
FROM hubs h
LEFT JOIN shipments s
ON h.hub_id = s.origin_hub_id

UNION ALL

SELECT h.hub_id, h.hub_name, s.shipment_id
FROM hubs h
RIGHT JOIN shipments s
ON h.hub_id = s.origin_hub_id
WHERE h.hub_id IS NULL;


-- Query 7: Shipments without delivery events

SELECT s.shipment_id, s.customer_id
FROM shipments s
LEFT JOIN delivery_events d
ON s.shipment_id = d.shipment_id
WHERE d.event_id IS NULL;


-- Query 8: Customers who have not made any shipments

SELECT cu.customer_id, cu.customer_name
FROM customers cu
LEFT JOIN shipments s
ON cu.customer_id = s.customer_id
WHERE s.shipment_id IS NULL;


-- Query 9: Carriers and their total shipment count

SELECT c.carrier_id, c.carrier_name,
       COUNT(s.shipment_id) AS total_shipments
FROM carriers c
LEFT JOIN shipments s
ON c.carrier_id = s.carrier_id
GROUP BY c.carrier_id, c.carrier_name;


-- Query 10: Shipments with their latest delivery event

SELECT s.shipment_id, d.event_type, d.event_time
FROM shipments s
LEFT JOIN delivery_events d
ON s.shipment_id = d.shipment_id
AND d.event_time = (
    SELECT MAX(d2.event_time)
    FROM delivery_events d2
    WHERE d2.shipment_id = s.shipment_id
);


-- Task 2: Subqueries using IN, EXISTS, ANY and ALL

-- Query 1: Customers who have shipped to every hub using IN

SELECT customer_id, customer_name
FROM customers
WHERE customer_id IN (
    SELECT customer_id
    FROM shipments
    GROUP BY customer_id
    HAVING COUNT(DISTINCT destination_hub_id) = (
        SELECT COUNT(*)
        FROM hubs
    )
);


-- Query 2: Customers who have shipped to every hub using EXISTS

SELECT cu.customer_id, cu.customer_name
FROM customers cu
WHERE NOT EXISTS (
    SELECT h.hub_id
    FROM hubs h
    WHERE NOT EXISTS (
        SELECT s.shipment_id
        FROM shipments s
        WHERE s.customer_id = cu.customer_id
        AND s.destination_hub_id = h.hub_id
    )
);


-- Query 3: Carriers whose average delay is above the overall average using ALL

SELECT c.carrier_id, c.carrier_name,
       AVG(DATEDIFF(s.actual_delivery, s.expected_delivery)) AS average_delay
FROM carriers c
INNER JOIN shipments s
ON c.carrier_id = s.carrier_id
WHERE s.actual_delivery IS NOT NULL
GROUP BY c.carrier_id, c.carrier_name
HAVING AVG(DATEDIFF(s.actual_delivery, s.expected_delivery)) > ALL (
    SELECT AVG(DATEDIFF(actual_delivery, expected_delivery))
    FROM shipments
    WHERE actual_delivery IS NOT NULL
);


-- Query 4: Carriers whose average delay is above the overall average using ANY

SELECT c.carrier_id, c.carrier_name,
       AVG(DATEDIFF(s.actual_delivery, s.expected_delivery)) AS average_delay
FROM carriers c
INNER JOIN shipments s
ON c.carrier_id = s.carrier_id
WHERE s.actual_delivery IS NOT NULL
GROUP BY c.carrier_id, c.carrier_name
HAVING AVG(DATEDIFF(s.actual_delivery, s.expected_delivery)) > ANY (
    SELECT AVG(DATEDIFF(actual_delivery, expected_delivery))
    FROM shipments
    WHERE actual_delivery IS NOT NULL
);


-- Task 3: Rewriting subqueries as joins

-- Query 1: Customers who have shipments using a subquery

SELECT customer_id, customer_name
FROM customers
WHERE customer_id IN (
    SELECT customer_id
    FROM shipments
);


-- Query 1 rewritten using JOIN

SELECT DISTINCT cu.customer_id, cu.customer_name
FROM customers cu
INNER JOIN shipments s
ON cu.customer_id = s.customer_id;


-- Query 2: Carriers having shipments using a subquery

SELECT carrier_id, carrier_name
FROM carriers
WHERE carrier_id IN (
    SELECT carrier_id
    FROM shipments
);


-- Query 2 rewritten using JOIN

SELECT DISTINCT c.carrier_id, c.carrier_name
FROM carriers c
INNER JOIN shipments s
ON c.carrier_id = s.carrier_id;


-- Task 4: Second-highest shipping cost per hub

SELECT h.hub_id, h.hub_name,
       (
           SELECT MAX(s1.shipping_cost)
           FROM shipments s1
           WHERE s1.origin_hub_id = h.hub_id
           AND s1.shipping_cost < (
               SELECT MAX(s2.shipping_cost)
               FROM shipments s2
               WHERE s2.origin_hub_id = h.hub_id
           )
       ) AS second_highest_cost
FROM hubs h;
