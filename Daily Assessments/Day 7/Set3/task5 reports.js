
// Task 5: MongoDB $lookup pipelines

// Query 1: Returns with customer feedback

db.returns.aggregate([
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
            return_id: 1,
            customer_id: 1,
            product_id: 1,
            return_reason: 1,
            feedback: 1
        }
    }
]);


// Query 2: Customers with their returns and feedback

db.customers.aggregate([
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
]);


// Query 3: Stores with return, refund and feedback details

db.stores.aggregate([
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
            store_id: 1,
            store_name: 1,
            region: 1,
            return_details: 1
        }
    }
]);
