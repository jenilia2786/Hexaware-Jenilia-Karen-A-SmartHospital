const database = db.getSiblingDB("retail_db");

// Create the sample product only when it does not already exist.
database.products.updateOne(
    { product_id: 1 },
    {
        $setOnInsert: {
            product_id: 1,
            product_name: "Laptop",
            category_id: 1,
            stock: 20,
            price: 50000
        }
    },
    { upsert: true }
);

// Reduce stock by 2 using an atomic update.
const result = database.products.updateOne(
    { product_id: 1, stock: { $gte: 2 } },
    { $inc: { stock: -2 } }
);

if (result.modifiedCount === 1) {
    print("Stock updated successfully");
} else {
    print("Stock was not updated. Product may not exist or stock is insufficient.");
}

database.products.findOne(
    { product_id: 1 },
    { _id: 0 }
);
