CREATE DATABASE IF NOT EXISTS HospitalDB;

USE HospitalDB;

-- 1. PATIENT TABLE

CREATE TABLE Patient (
    patient_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_name VARCHAR(100) NOT NULL,
    date_of_birth DATE,
    gender VARCHAR(10),
    phone VARCHAR(15),
    address VARCHAR(255)
);

-- 2. DEPARTMENT TABLE

CREATE TABLE Department (
    department_id INT AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(100) NOT NULL UNIQUE
);

-- 3. DOCTOR TABLE

CREATE TABLE Doctor (
    doctor_id INT AUTO_INCREMENT PRIMARY KEY,
    doctor_name VARCHAR(100) NOT NULL,
    specialization VARCHAR(100),
    department_id INT NOT NULL,

    CONSTRAINT fk_doctor_department
        FOREIGN KEY (department_id)
        REFERENCES Department(department_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- 4. VISIT TABLE

CREATE TABLE Visit (
    visit_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    visit_date DATE NOT NULL,
    diagnosis VARCHAR(255),
    prescription TEXT,

    CONSTRAINT chk_visit_date
        CHECK (visit_date >= '2000-01-01'),

    CONSTRAINT fk_visit_patient
        FOREIGN KEY (patient_id)
        REFERENCES Patient(patient_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,

    CONSTRAINT fk_visit_doctor
        FOREIGN KEY (doctor_id)
        REFERENCES Doctor(doctor_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- 5. BILLING TABLE

CREATE TABLE Billing (
    billing_id INT AUTO_INCREMENT PRIMARY KEY,
    visit_id INT NOT NULL UNIQUE,
    bill_amount DECIMAL(10,2) NOT NULL,
    payment_status VARCHAR(20) NOT NULL DEFAULT 'Open',

    CONSTRAINT chk_bill_amount
        CHECK (bill_amount >= 0),

    CONSTRAINT chk_payment_status
        CHECK (payment_status IN ('Open', 'Paid', 'Pending')),

    CONSTRAINT fk_billing_visit
        FOREIGN KEY (visit_id)
        REFERENCES Visit(visit_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);

-- DISPLAY CREATED TABLES

SHOW TABLES;