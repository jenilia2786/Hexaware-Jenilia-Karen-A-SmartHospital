
// Task 5: Single-document stock update using MongoDB

use("retail_db");

db.products.insertOne({
    product_id: 1,
    product_name: "Laptop",
    category_id: 1,
    stock: 20,
    price: 50000
});

db.products.updateOne(
    { product_id: 1 },
    {
        $inc: { stock: -2 }
    }
);

print("Stock updated successfully");

db.products.findOne({
    product_id: 1
});
