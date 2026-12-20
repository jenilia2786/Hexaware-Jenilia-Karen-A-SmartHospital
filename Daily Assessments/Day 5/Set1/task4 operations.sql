USE RetailInventoryDB;

-- PART A: CORRECT SUPPLIER PHONE NUMBER

-- Display supplier details BEFORE update
SELECT *
FROM Supplier
WHERE supplier_id = 1;

-- Update supplier phone number
UPDATE Supplier
SET supplier_phone = '9998887770'
WHERE supplier_id = 1;

-- Display supplier details AFTER update
SELECT *
FROM Supplier
WHERE supplier_id = 1;

-- PART B: REMOVE DISCONTINUED PRODUCT SKU010

-- Display product BEFORE deletion
SELECT *
FROM Product
WHERE sku = 'SKU010';

-- Display related inventory BEFORE deletion
SELECT *
FROM Inventory
WHERE product_id = 10;

-- Delete discontinued product
DELETE FROM Product
WHERE sku = 'SKU010';

-- Display product AFTER deletion
SELECT *
FROM Product
WHERE sku = 'SKU010';

-- Display related inventory AFTER deletion
SELECT *
FROM Inventory
WHERE product_id = 10;