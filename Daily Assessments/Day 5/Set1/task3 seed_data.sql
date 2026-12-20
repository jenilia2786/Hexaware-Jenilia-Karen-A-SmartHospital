USE RetailInventoryDB;

-- 1. Insert 10 suppliers
INSERT INTO Supplier VALUES
(1,'ABC Traders','9876543210'),
(2,'Global Supplies','9876543211'),
(3,'Tech Distributors','9876543212'),
(4,'Fresh Products','9876543213'),
(5,'Prime Wholesale','9876543214'),
(6,'Metro Suppliers','9876543215'),
(7,'Smart Vendors','9876543216'),
(8,'Universal Traders','9876543217'),
(9,'Elite Supplies','9876543218'),
(10,'Reliable Products','9876543219');

-- 2. Insert 10 product categories
INSERT INTO ProductCategory VALUES
(1,'Electronics'),
(2,'Furniture'),
(3,'Clothing'),
(4,'Food'),
(5,'Stationery'),
(6,'Accessories'),
(7,'Appliances'),
(8,'Sports'),
(9,'Books'),
(10,'Toys');

-- 3. Insert 10 warehouses
INSERT INTO Warehouse VALUES
(1,'Chennai Warehouse'),
(2,'Bangalore Warehouse'),
(3,'Mumbai Warehouse'),
(4,'Delhi Warehouse'),
(5,'Hyderabad Warehouse'),
(6,'Pune Warehouse'),
(7,'Kochi Warehouse'),
(8,'Coimbatore Warehouse'),
(9,'Kolkata Warehouse'),
(10,'Jaipur Warehouse');

-- 4. Insert 10 products
INSERT INTO Product VALUES
(1,'SKU001','Laptop',1,1),
(2,'SKU002','Office Chair',2,2),
(3,'SKU003','T Shirt',3,3),
(4,'SKU004','Rice Bag',4,4),
(5,'SKU005','Notebook',5,5),
(6,'SKU006','Headphones',6,6),
(7,'SKU007','Mixer Grinder',7,7),
(8,'SKU008','Football',8,8),
(9,'SKU009','Python Book',9,9),
(10,'SKU010','Toy Car',10,10);

-- 5. Insert 10 inventory records
INSERT INTO Inventory VALUES
(1,1,1,50,10),
(2,2,2,40,8),
(3,3,3,100,20),
(4,4,4,200,30),
(5,5,5,150,25),
(6,6,6,60,10),
(7,7,7,35,5),
(8,8,8,70,15),
(9,9,9,90,20),
(10,10,10,45,10);

-- Verify all records
SELECT * FROM Supplier;
SELECT * FROM ProductCategory;
SELECT * FROM Warehouse;
SELECT * FROM Product;
SELECT * FROM Inventory;

-- Count records in each table
SELECT 'Supplier' AS Table_Name, COUNT(*) AS Total_Records
FROM Supplier
UNION ALL
SELECT 'ProductCategory', COUNT(*) FROM ProductCategory
UNION ALL
SELECT 'Warehouse', COUNT(*) FROM Warehouse
UNION ALL
SELECT 'Product', COUNT(*) FROM Product
UNION ALL
SELECT 'Inventory', COUNT(*) FROM Inventory;


-- =====================================================
-- FOUR DELIBERATELY FAILING INSERTS
-- Execute EACH statement separately.
-- These are expected to produce errors.
-- =====================================================

-- 1. Duplicate key: SKU001 already exists
INSERT INTO Product
(sku, product_name, supplier_id, category_id)
VALUES ('SKU001','Duplicate Laptop',1,1);

-- 2. Missing parent: supplier_id 99 does not exist
INSERT INTO Product
(sku, product_name, supplier_id, category_id)
VALUES ('SKU011','Tablet',99,1);

-- 3. Negative quantity violates CHECK constraint
INSERT INTO Inventory
(product_id, warehouse_id, quantity, reorder_level)
VALUES (1,1,-10,5);

-- 4. NULL in mandatory column
INSERT INTO Supplier
(supplier_name, supplier_phone)
VALUES ('Test Supplier',NULL);