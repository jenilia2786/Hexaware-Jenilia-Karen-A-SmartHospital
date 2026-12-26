
// Task 5: Select database

db = db.getSiblingDB("RetailOrderDB");

// Create sample orders

db.orders.drop();

db.orders.insertMany([
    { orderId: 1001, customerName: "Arun", orderStatus: "Pending", totalAmount: 56000 },
    { orderId: 1002, customerName: "Priya", orderStatus: "Completed", totalAmount: 1200 },
    { orderId: 1003, customerName: "Kavin", orderStatus: "Pending", totalAmount: 15000 },
    { orderId: 1004, customerName: "Arun", orderStatus: "Pending", totalAmount: 56000 },
    { orderId: 1005, customerName: "Priya", orderStatus: "Completed", totalAmount: 2500 }
]);

print("Database and collection created successfully");

// Task 5: Create MongoDB view

db.order_status_counts.drop();

db.createView(
    "order_status_counts",
    "orders",
    [
        {
            $group: {
                _id: "$orderStatus",
                totalOrders: { $sum: 1 }
            }
        },
        {
            $project: {
                _id: 0,
                orderStatus: "$_id",
                totalOrders: 1
            }
        }
    ]
);

print("MongoDB view created successfully");

// Display collection

print("Orders Collection:");
printjson(db.orders.find().toArray());

// Display view

print("Order Status Counts:");
printjson(db.order_status_counts.find().toArray());