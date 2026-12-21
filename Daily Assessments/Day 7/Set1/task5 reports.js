const database = db.getSiblingDB("logistics_db");

// Sample data
if (database.customers.countDocuments() === 0) {
    database.customers.insertMany([
        { customer_id: 1, customer_name: "Arun Traders" },
        { customer_id: 2, customer_name: "Priya Stores" },
        { customer_id: 3, customer_name: "Kumar Exports" }
    ]);
}

if (database.carriers.countDocuments() === 0) {
    database.carriers.insertMany([
        { carrier_id: 1, carrier_name: "BlueDart Express", service_tier: "Air" },
        { carrier_id: 2, carrier_name: "SwiftFreight", service_tier: "Surface" },
        { carrier_id: 3, carrier_name: "MetroCargo", service_tier: "Express" }
    ]);
}

if (database.shipments.countDocuments() === 0) {
    database.shipments.insertMany([
        {
            shipment_id: 101, customer_id: 1, carrier_id: 1,
            origin_hub_id: 1, destination_hub_id: 2, employee_id: 101,
            shipping_cost: 1500, ship_date: new Date("2026-12-01"),
            expected_delivery: new Date("2026-12-04"),
            actual_delivery: new Date("2026-12-07")
        },
        {
            shipment_id: 102, customer_id: 2, carrier_id: 2,
            origin_hub_id: 2, destination_hub_id: 3, employee_id: 102,
            shipping_cost: 900, ship_date: new Date("2026-12-02"),
            expected_delivery: new Date("2026-12-05"),
            actual_delivery: new Date("2026-12-06")
        },
        {
            shipment_id: 103, customer_id: 3, carrier_id: 3,
            origin_hub_id: 1, destination_hub_id: 3, employee_id: 103,
            shipping_cost: 2000, ship_date: new Date("2026-12-03"),
            expected_delivery: new Date("2026-12-06"),
            actual_delivery: new Date("2026-12-10")
        }
    ]);
}

if (database.delivery_events.countDocuments() === 0) {
    database.delivery_events.insertMany([
        { event_id: 1, shipment_id: 101, event_type: "Dispatched", event_time: new Date("2026-12-01") },
        { event_id: 2, shipment_id: 101, event_type: "Delivered", event_time: new Date("2026-12-07") },
        { event_id: 3, shipment_id: 102, event_type: "Delivered", event_time: new Date("2026-12-06") },
        { event_id: 4, shipment_id: 103, event_type: "Delivered", event_time: new Date("2026-12-10") }
    ]);
}

print("Query 1: Shipments with delivery events");
database.shipments.aggregate([
    {
        $lookup: {
            from: "delivery_events",
            localField: "shipment_id",
            foreignField: "shipment_id",
            as: "delivery_details"
        }
    }
]).forEach(printjson);

print("Query 2: Customers with their shipments");
database.customers.aggregate([
    {
        $lookup: {
            from: "shipments",
            localField: "customer_id",
            foreignField: "customer_id",
            as: "shipment_details"
        }
    }
]).forEach(printjson);

print("Query 3: Average delivery delay for each carrier");
database.carriers.aggregate([
    {
        $lookup: {
            from: "shipments",
            localField: "carrier_id",
            foreignField: "carrier_id",
            as: "shipments"
        }
    },
    { $unwind: "$shipments" },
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
            average_delay_days: {
                $avg: {
                    $divide: [
                        { $subtract: ["$shipments.actual_delivery", "$shipments.expected_delivery"] },
                        86400000
                    ]
                }
            }
        }
    }
]).forEach(printjson);
