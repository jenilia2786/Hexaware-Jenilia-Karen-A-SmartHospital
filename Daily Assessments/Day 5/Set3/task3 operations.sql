USE HospitalDB;

-- 1. Add insurance_id column to Patient
ALTER TABLE Patient
ADD insurance_id VARCHAR(30);

-- Verify the new column
DESCRIBE Patient;

-- 2. Rename Billing table to PatientBilling
RENAME TABLE Billing TO PatientBilling;

-- Verify renamed table
SHOW TABLES;

-- 3. Drop the visit date constraint
ALTER TABLE Visit
DROP CHECK chk_visit_date;

-- Verify Visit table structure
SHOW CREATE TABLE Visit;