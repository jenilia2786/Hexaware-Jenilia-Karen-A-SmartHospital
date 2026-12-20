USE HospitalDB;

-- DISPLAY NORMALISED DATA

SELECT
    p.patient_id,
    p.patient_name,
    p.address,
    d.doctor_name,
    dept.department_name,
    v.visit_date,
    v.diagnosis,
    v.prescription,
    b.bill_amount,
    b.payment_status
FROM Patient p
JOIN Visit v
    ON p.patient_id = v.patient_id
JOIN Doctor d
    ON v.doctor_id = d.doctor_id
JOIN Department dept
    ON d.department_id = dept.department_id
LEFT JOIN PatientBilling b
    ON v.visit_id = b.visit_id
ORDER BY v.visit_date;

-- DISPLAY RECORD COUNTS

SELECT COUNT(*) AS TotalPatients
FROM Patient;

SELECT COUNT(*) AS TotalDepartments
FROM Department;

SELECT COUNT(*) AS TotalDoctors
FROM Doctor;

SELECT COUNT(*) AS TotalVisits
FROM Visit;

SELECT COUNT(*) AS TotalBills
FROM PatientBilling;