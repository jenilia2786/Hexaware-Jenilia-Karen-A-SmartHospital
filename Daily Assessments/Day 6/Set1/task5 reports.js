use("RetailSalesDB");

// Task 5: MongoDB Aggregation Pipelines

// Pipeline 1: Month-wise Sales

db.orders.aggregate([
    {
        $unwind: "$items"
    },
    {
        $group: {
            _id: {
                month: {
                    $dateToString: {
                        format: "%Y-%m",
                        date: "$orderDate"
                    }
                }
            },
            monthlySales: {
                $sum: {
                    $multiply: [
                        "$items.quantity",
                        "$items.unitPrice"
                    ]
                }
            }
        }
    },
    {
        $sort: {
            "_id.month": 1
        }
    }
]);


// Pipeline 2: Top 5 Products

db.orders.aggregate([
    {
        $unwind: "$items"
    },
    {
        $group: {
            _id: "$items.productId",
            productName: {
                $first: "$items.productName"
            },
            totalRevenue: {
                $sum: {
                    $multiply: [
                        "$items.quantity",
                        "$items.unitPrice"
                    ]
                }
            }
        }
    },
    {
        $sort: {
            totalRevenue: -1
        }
    },
    {
        $limit: 5
    }
]);


// Pipeline 3: Average Basket Value per City

db.orders.aggregate([
    {
        $unwind: "$items"
    },
    {
        $group: {
            _id: {
                orderId: "$orderId",
                city: "$city"
            },
            orderTotal: {
                $sum: {
                    $multiply: [
                        "$items.quantity",
                        "$items.unitPrice"
                    ]
                }
            }
        }
    },
    {
        $group: {
            _id: "$_id.city",
            averageBasketValue: {
                $avg: "$orderTotal"
            }
        }
    },
    {
        $sort: {
            averageBasketValue: -1
        }
    }
]);