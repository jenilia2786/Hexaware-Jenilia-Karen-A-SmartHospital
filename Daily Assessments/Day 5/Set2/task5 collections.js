// Select database
db = db.getSiblingDB("BankActivityDB");

// Remove old collection if it already exists
db.activityLogs.drop();

// Create capped collection
db.createCollection("activityLogs", {
    capped: true,
    size: 1048576,
    max: 1000
});

// Insert 20 activity documents
db.activityLogs.insertMany([
    {customerId:"C001", eventType:"LOGIN", timestamp:ISODate("2026-12-20T09:00:00Z"), device:"Mobile"},
    {customerId:"C001", eventType:"TRANSFER", timestamp:ISODate("2026-12-20T09:10:00Z"), device:"Mobile"},
    {customerId:"C002", eventType:"LOGIN", timestamp:ISODate("2026-12-20T09:15:00Z"), device:"Laptop"},
    {customerId:"C001", eventType:"LOGIN", timestamp:ISODate("2026-12-20T10:00:00Z"), device:"Laptop"},
    {customerId:"C003", eventType:"LOGIN", timestamp:ISODate("2026-12-20T10:15:00Z"), device:"Mobile"},
    {customerId:"C001", eventType:"LOGIN", timestamp:ISODate("2026-12-20T11:00:00Z"), device:"Mobile"},
    {customerId:"C002", eventType:"TRANSFER", timestamp:ISODate("2026-12-20T11:20:00Z"), device:"Laptop"},
    {customerId:"C004", eventType:"LOGIN", timestamp:ISODate("2026-12-20T11:30:00Z"), device:"Tablet"},
    {customerId:"C001", eventType:"LOGIN", timestamp:ISODate("2026-12-20T12:00:00Z"), device:"Laptop"},
    {customerId:"C005", eventType:"LOGIN", timestamp:ISODate("2026-12-20T12:15:00Z"), device:"Mobile"},
    {customerId:"C001", eventType:"LOGIN", timestamp:ISODate("2026-12-20T13:00:00Z"), device:"Mobile"},
    {customerId:"C003", eventType:"TRANSFER", timestamp:ISODate("2026-12-20T13:20:00Z"), device:"Laptop"},
    {customerId:"C002", eventType:"LOGIN", timestamp:ISODate("2026-12-20T14:00:00Z"), device:"Mobile"},
    {customerId:"C001", eventType:"LOGIN", timestamp:ISODate("2026-12-20T15:00:00Z"), device:"Laptop"},
    {customerId:"C004", eventType:"LOGOUT", timestamp:ISODate("2026-12-20T15:15:00Z"), device:"Tablet"},
    {customerId:"C005", eventType:"TRANSFER", timestamp:ISODate("2026-12-20T16:00:00Z"), device:"Mobile"},
    {customerId:"C003", eventType:"LOGIN", timestamp:ISODate("2026-12-20T16:30:00Z"), device:"Laptop"},
    {customerId:"C002", eventType:"LOGOUT", timestamp:ISODate("2026-12-20T17:00:00Z"), device:"Mobile"},
    {customerId:"C004", eventType:"LOGIN", timestamp:ISODate("2026-12-20T17:30:00Z"), device:"Tablet"},
    {customerId:"C005", eventType:"LOGIN", timestamp:ISODate("2026-12-20T18:00:00Z"), device:"Mobile"}
]);

// Display all activity logs
db.activityLogs.find();

// Count inserted documents
db.activityLogs.countDocuments();

// Find the last five login events of customer C001
db.activityLogs.find({
    customerId: "C001",
    eventType: "LOGIN"
})
.sort({timestamp: -1})
.limit(5);