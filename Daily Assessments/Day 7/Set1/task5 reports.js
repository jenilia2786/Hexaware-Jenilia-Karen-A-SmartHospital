
// Task 5: MongoDB $lookup pipelines

// Query 1: Shipments with delivery events

db.shipments.aggregate([
    {
        $lookup: {
            from: "delivery_events",
            localField: "shipment_id",
            foreignField: "shipment_id",
            as: "delivery_events"
        }
    },
    {
        $project: {
            shipment_id: 1,
            customer_id: 1,
            carrier_id: 1,
            delivery_events: 1
        }
    }
]);


// Query 2: Customers with their shipments

db.customers.aggregate([
    {
        $lookup: {
            from: "shipments",
            localField: "customer_id",
            foreignField: "customer_id",
            as: "shipments"
        }
    },
    {
        $project: {
            customer_id: 1,
            customer_name: 1,
            shipments: 1
        }
    }
]);


// Query 3: Carriers with delay statistics

db.carriers.aggregate([
    {
        $lookup: {
            from: "shipments",
            localField: "carrier_id",
            foreignField: "carrier_id",
            as: "shipments"
        }
    },
    {
        $unwind: "$shipments"
    },
    {
        $match: {
            "shipments.actual_delivery": { $ne: null },
            "shipments.expected_delivery": { $ne: null }
        }
    },
    {
        $group: {
            _id: "$carrier_id",
            carrier_name: { $first: "$carrier_name" },
            total_shipments: { $sum: 1 },
            average_delay: {
                $avg: {
                    $divide: [
                        {
                            $subtract: [
                                "$shipments.actual_delivery",
                                "$shipments.expected_delivery"
                            ]
                        },
                        86400000
                    ]
                }
            }
        }
    },
    {
        $project: {
            _id: 0,
            carrier_id: "$_id",
            carrier_name: 1,
            total_shipments: 1,
            average_delay: 1
        }
    }
]);
