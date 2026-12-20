use("TelecomDB");

// Task 5: MongoDB Aggregation Pipelines

// Pipeline 1: Hourly Usage

db.usage_records.aggregate([
    {
        $match: {
            usageDate: { $type: "date" }
        }
    },
    {
        $group: {
            _id: {
                hour: {
                    $hour: "$usageDate"
                }
            },
            totalCallMinutes: {
                $sum: "$callMinutes"
            },
            totalDataUsedMb: {
                $sum: "$dataUsedMb"
            },
            totalSessions: {
                $sum: 1
            }
        }
    },
    {
        $sort: {
            "_id.hour": 1
        }
    }
]);

// Pipeline 2: Average Session Length

db.usage_records.aggregate([
    {
        $match: {
            sessionLengthMinutes: { $type: "number" }
        }
    },
    {
        $group: {
            _id: null,
            averageSessionLength: {
                $avg: "$sessionLengthMinutes"
            },
            totalSessions: {
                $sum: 1
            }
        }
    },
    {
        $project: {
            _id: 0,
            averageSessionLength: {
                $round: ["$averageSessionLength", 2]
            },
            totalSessions: 1
        }
    },
    {
        $sort: {
            averageSessionLength: -1
        }
    }
]);

// Pipeline 3: Busiest Cell Tower

db.usage_records.aggregate([
    {
        $match: {
            cellTower: { $exists: true, $ne: null }
        }
    },
    {
        $group: {
            _id: "$cellTower",
            totalSessions: {
                $sum: 1
            },
            totalDataUsedMb: {
                $sum: "$dataUsedMb"
            }
        }
    },
    {
        $sort: {
            totalSessions: -1
        }
    },
    {
        $limit: 1
    }
]);