const database = db.getSiblingDB("retail_returns_db");

// Sample data
if (database.customers.countDocuments() === 0) {
    database.customers.insertMany([
        { customer_id: 1, customer_name: "Arun", phone: "9876500001" },
        { customer_id: 2, customer_name: "Priya", phone: "9876500002" },
        { customer_id: 3, customer_name: "Kumar", phone: "9876500003" }
    ]);
}

if (database.stores.countDocuments() === 0) {
    database.stores.insertMany([
        { store_id: 1, store_name: "Coimbatore Store", region: "West" },
        { store_id: 2, store_name: "Chennai Store", region: "South" }
    ]);
}

if (database.products.countDocuments() === 0) {
    database.products.insertMany([
        { product_id: 1, product_name: "Laptop", category_id: 1 },
        { product_id: 2, product_name: "Mouse", category_id: 1 },
        { product_id: 3, product_name: "Phone", category_id: 2 }
    ]);
}

if (database.returns.countDocuments() === 0) {
    database.returns.insertMany([
        { return_id: 301, customer_id: 1, product_id: 1, store_id: 1, employee_id: 101, return_date: new Date("2026-11-02"), return_reason: "Damaged" },
        { return_id: 302, customer_id: 2, product_id: 2, store_id: 1, employee_id: 102, return_date: new Date("2026-11-10"), return_reason: "Wrong item" },
        { return_id: 303, customer_id: 3, product_id: 3, store_id: 2, employee_id: 103, return_date: new Date("2026-12-01"), return_reason: "Not working" }
    ]);
}

if (database.refunds.countDocuments() === 0) {
    database.refunds.insertMany([
        { refund_id: 1, return_id: 301, refund_amount: 50000, refund_date: new Date("2026-11-05") },
        { refund_id: 2, return_id: 303, refund_amount: 20000, refund_date: new Date("2026-12-03") }
    ]);
}

if (database.returns_feedback.countDocuments() === 0) {
    database.returns_feedback.insertMany([
        { feedback_id: 1, return_id: 301, feedback_text: "Refund received", rating: 5 },
        { feedback_id: 2, return_id: 302, feedback_text: "Waiting for refund", rating: 3 },
        { feedback_id: 3, return_id: 303, feedback_text: "Quick replacement", rating: 4 }
    ]);
}

// Task 5: MongoDB $lookup pipelines

print("Query 1: Returns with customer feedback");
database.returns.aggregate([
    {
        $lookup: {
            from: "returns_feedback",
            localField: "return_id",
            foreignField: "return_id",
            as: "feedback"
        }
    },
    {
        $project: {
            _id: 0,
            return_id: 1,
            customer_id: 1,
            product_id: 1,
            return_reason: 1,
            feedback: 1
        }
    }
]).forEach(printjson);

print("Query 2: Customers with their returns and feedback");
database.customers.aggregate([
    {
        $lookup: {
            from: "returns",
            localField: "customer_id",
            foreignField: "customer_id",
            as: "returns"
        }
    },
    {
        $unwind: {
            path: "$returns",
            preserveNullAndEmptyArrays: true
        }
    },
    {
        $lookup: {
            from: "returns_feedback",
            localField: "returns.return_id",
            foreignField: "return_id",
            as: "feedback"
        }
    },
    {
        $group: {
            _id: "$customer_id",
            customer_name: { $first: "$customer_name" },
            return_details: {
                $push: {
                    return_id: "$returns.return_id",
                    return_reason: "$returns.return_reason",
                    feedback: "$feedback"
                }
            }
        }
    },
    {
        $project: {
            _id: 0,
            customer_id: "$_id",
            customer_name: 1,
            return_details: 1
        }
    }
]).forEach(printjson);

print("Query 3: Stores with return, refund and feedback details");
database.stores.aggregate([
    {
        $lookup: {
            from: "returns",
            let: { storeNumber: "$store_id" },
            pipeline: [
                {
                    $match: {
                        $expr: {
                            $eq: ["$store_id", "$$storeNumber"]
                        }
                    }
                },
                {
                    $lookup: {
                        from: "refunds",
                        localField: "return_id",
                        foreignField: "return_id",
                        as: "refund_details"
                    }
                },
                {
                    $lookup: {
                        from: "returns_feedback",
                        localField: "return_id",
                        foreignField: "return_id",
                        as: "feedback"
                    }
                }
            ],
            as: "return_details"
        }
    },
    {
        $project: {
            _id: 0,
            store_id: 1,
            store_name: 1,
            region: 1,
            return_details: 1
        }
    }
]).forEach(printjson);
