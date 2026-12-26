
db = db.getSiblingDB("TelecomDB");

db.notifications.drop();

db.notifications.insertMany([
    {
        notificationId: 1,
        subscriberId: 101,
        message: "Recharge successful",
        isRead: false
    },
    {
        notificationId: 2,
        subscriberId: 101,
        message: "Your balance is low",
        isRead: true
    },
    {
        notificationId: 3,
        subscriberId: 102,
        message: "Your balance is below 50 units",
        isRead: false
    },
    {
        notificationId: 4,
        subscriberId: 102,
        message: "Recharge reminder",
        isRead: false
    },
    {
        notificationId: 5,
        subscriberId: 103,
        message: "Recharge successful",
        isRead: true
    },
    {
        notificationId: 6,
        subscriberId: 105,
        message: "Your balance is low",
        isRead: false
    }
]);

print("Database and collection created successfully");

db.unread_notification_count.drop();

db.createView(
    "unread_notification_count",
    "notifications",
    [
        {
            $match: {
                isRead: false
            }
        },
        {
            $group: {
                _id: "$subscriberId",
                unreadCount: {
                    $sum: 1
                }
            }
        },
        {
            $project: {
                _id: 0,
                subscriberId: "$_id",
                unreadCount: 1
            }
        },
        {
            $sort: {
                subscriberId: 1
            }
        }
    ]
);

print("MongoDB view created successfully");

print("Notifications Collection:");
printjson(db.notifications.find().toArray());

print("Unread Notification Count:");
printjson(db.unread_notification_count.find().toArray());
