
db = db.getSiblingDB("InsuranceDB");

db.customer_communications.drop();

db.customer_communications.insertMany([
    {
        communicationId: 1,
        customerName: "Arun",
        communicationType: "Complaint",
        message: "Policy renewal delay",
        status: "Unresolved"
    },
    {
        communicationId: 2,
        customerName: "Priya",
        communicationType: "Query",
        message: "Premium details requested",
        status: "Resolved"
    },
    {
        communicationId: 3,
        customerName: "Kavin",
        communicationType: "Complaint",
        message: "Claim status not updated",
        status: "Unresolved"
    },
    {
        communicationId: 4,
        customerName: "Divya",
        communicationType: "Complaint",
        message: "Incorrect premium amount",
        status: "Resolved"
    },
    {
        communicationId: 5,
        customerName: "Arun",
        communicationType: "Complaint",
        message: "Renewal confirmation pending",
        status: "Unresolved"
    }
]);

print("Database and collection created successfully");

db.unresolved_complaints.drop();

db.createView(
    "unresolved_complaints",
    "customer_communications",
    [
        {
            $match: {
                communicationType: "Complaint",
                status: "Unresolved"
            }
        },
        {
            $project: {
                _id: 0,
                communicationId: 1,
                customerName: 1,
                message: 1,
                status: 1
            }
        }
    ]
);

print("MongoDB view created successfully");
print("Unresolved Customer Complaints:");

printjson(db.unresolved_complaints.find().toArray());
