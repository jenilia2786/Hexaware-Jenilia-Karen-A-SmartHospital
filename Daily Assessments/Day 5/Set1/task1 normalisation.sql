USE RetailInventoryDB;

SELECT
    p.sku,
    p.product_name,
    pc.category_name,
    s.supplier_name,
    s.supplier_phone,
    w.warehouse_name,
    i.quantity,
    i.reorder_level
FROM Product p
INNER JOIN Supplier s
    ON p.supplier_id = s.supplier_id
INNER JOIN ProductCategory pc
    ON p.category_id = pc.category_id
INNER JOIN Inventory i
    ON p.product_id = i.product_id
INNER JOIN Warehouse w
    ON i.warehouse_id = w.warehouse_id
ORDER BY p.sku;

SELECT 'Supplier' AS Table_Name, COUNT(*) AS Total_Records
FROM Supplier

UNION ALL

SELECT 'ProductCategory', COUNT(*)
FROM ProductCategory

UNION ALL

SELECT 'Warehouse', COUNT(*)
FROM Warehouse

UNION ALL

SELECT 'Product', COUNT(*)
FROM Product

UNION ALL

SELECT 'Inventory', COUNT(*)
FROM Inventory;