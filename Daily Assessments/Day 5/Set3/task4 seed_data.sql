USE HospitalDB;

-- 1. INSERT 10 PATIENTS

INSERT INTO Patient
(patient_name, address, phone, email, insurance_id)
VALUES
('Arun Kumar', 'Chennai', '9876500001', 'arun@gmail.com', 'INS001'),
('Priya Sharma', 'Trichy', '9876500002', 'priya@gmail.com', 'INS002'),
('Rahul Das', 'Coimbatore', '9876500003', 'rahul@gmail.com', 'INS003'),
('Divya Raj', 'Madurai', '9876500004', 'divya@gmail.com', 'INS004'),
('Kiran Kumar', 'Salem', '9876500005', 'kiran@gmail.com', 'INS005'),
('Sneha Roy', 'Chennai', '9876500006', 'sneha@gmail.com', 'INS006'),
('Vijay Anand', 'Trichy', '9876500007', 'vijay@gmail.com', 'INS007'),
('Anu Priya', 'Erode', '9876500008', 'anu@gmail.com', 'INS008'),
('Ravi Shankar', 'Thanjavur', '9876500009', 'ravi@gmail.com', 'INS009'),
('Meena Devi', 'Karur', '9876500010', 'meena@gmail.com', 'INS010');

-- 2. INSERT DEPARTMENTS

INSERT INTO Department (department_name)
VALUES
('Cardiology'),
('Neurology'),
('Orthopaedics'),
('General Medicine');

-- 3. INSERT DOCTORS

INSERT INTO Doctor (doctor_name, department_id)
VALUES
('Dr. Suresh', 1),
('Dr. Kavitha', 2),
('Dr. Manoj', 3),
('Dr. Priya', 4),
('Dr. Anand', 1);

-- 4. INSERT VISITS

INSERT INTO Visit
(patient_id, doctor_id, visit_date, diagnosis, prescription)
VALUES
(1, 1, '2026-10-05', 'Heart checkup', 'ECG and medication'),
(2, 2, '2026-10-10', 'Migraine', 'Pain relief medication'),
(3, 3, '2026-10-15', 'Knee pain', 'Physiotherapy'),
(4, 4, '2026-11-01', 'Fever', 'Paracetamol'),
(5, 1, '2026-11-05', 'Chest pain', 'ECG and follow-up'),
(6, 2, '2026-11-12', 'Headache', 'Medication'),
(7, 3, '2026-11-20', 'Back pain', 'Exercise and medication'),
(8, 4, '2026-12-01', 'Cold and cough', 'Cough syrup'),
(9, 5, '2026-12-05', 'Blood pressure', 'BP medication'),
(10, 1, '2026-12-10', 'Heart checkup', 'ECG and review');

-- 5. INSERT BILLING RECORDS

INSERT INTO PatientBilling
(visit_id, bill_amount, payment_status)
VALUES
(1, 1500.00, 'Paid'),
(2, 1000.00, 'Open'),
(3, 2000.00, 'Paid'),
(4, 500.00, 'Pending'),
(5, 2500.00, 'Open'),
(6, 800.00, 'Paid'),
(7, 1200.00, 'Pending'),
(8, 600.00, 'Open'),
(9, 1800.00, 'Paid'),
(10, 2200.00, 'Open');


-- =========================================
-- 6. DISPLAY ALL INSERTED RECORDS
-- =========================================

SELECT * FROM Patient;
SELECT * FROM Department;
SELECT * FROM Doctor;
SELECT * FROM Visit;
SELECT * FROM PatientBilling;

-- 7. UPDATE PATIENT DETAILS

-- Before update
SELECT *
FROM Patient
WHERE patient_id = 1;

-- Update patient phone number
UPDATE Patient
SET phone = '9999900001'
WHERE patient_id = 1;

-- After update
SELECT *
FROM Patient
WHERE patient_id = 1;


-- =========================================
-- 8. DELETE A VISIT
-- =========================================

-- Before deletion
SELECT *
FROM Visit
WHERE visit_id = 10;

SELECT *
FROM PatientBilling
WHERE visit_id = 10;

-- Delete related billing first
DELETE FROM PatientBilling
WHERE visit_id = 10;

-- Delete the visit
DELETE FROM Visit
WHERE visit_id = 10;

-- After deletion
SELECT *
FROM Visit
WHERE visit_id = 10;

SELECT *
FROM PatientBilling
WHERE visit_id = 10;

-- 9. PATIENTS VISITED IN NOVEMBER 2026

SELECT
    p.patient_id,
    p.patient_name,
    v.visit_date,
    v.diagnosis
FROM Patient p
JOIN Visit v
    ON p.patient_id = v.patient_id
WHERE v.visit_date >= '2026-11-01'
  AND v.visit_date < '2026-12-01';

-- 10. DOCTORS OF CARDIOLOGY DEPARTMENT

SELECT
    d.doctor_id,
    d.doctor_name,
    dept.department_name
FROM Doctor d
JOIN Department dept
    ON d.department_id = dept.department_id
WHERE dept.department_name LIKE '%Cardio%';


-- 11. ALL DOCTORS OF DEPARTMENTS

SELECT
    d.doctor_name,
    dept.department_name
FROM Doctor d
JOIN Department dept
    ON d.department_id = dept.department_id
WHERE dept.department_name LIKE '%Medicine%';