use("InsuranceDB");

// Task 5: MongoDB Aggregation Pipelines

// Pipeline 1: Claims per Status

db.claims.aggregate([
    {
        $match: {
            claimStatus: { $exists: true, $ne: null }
        }
    },
    {
        $group: {
            _id: "$claimStatus",
            totalClaims: {
                $sum: 1
            },
            totalClaimAmount: {
                $sum: "$claimAmount"
            }
        }
    },
    {
        $sort: {
            totalClaims: -1
        }
    }
]);

// Pipeline 2: Average Settlement Time

db.claims.aggregate([
    {
        $match: {
            claimDate: { $type: "date" },
            settlementDate: { $type: "date" }
        }
    },
    {
        $group: {
            _id: null,
            averageSettlementDays: {
                $avg: {
                    $dateDiff: {
                        startDate: "$claimDate",
                        endDate: "$settlementDate",
                        unit: "day"
                    }
                }
            }
        }
    },
    {
        $project: {
            _id: 0,
            averageSettlementDays: {
                $round: ["$averageSettlementDays", 2]
            }
        }
    },
    {
        $sort: {
            averageSettlementDays: 1
        }
    }
]);

// Pipeline 3: Top 3 Damage Categories

db.claims.aggregate([
    {
        $match: {
            damageCategory: { $exists: true, $ne: null }
        }
    },
    {
        $group: {
            _id: "$damageCategory",
            totalClaims: {
                $sum: 1
            },
            totalClaimAmount: {
                $sum: "$claimAmount"
            }
        }
    },
    {
        $sort: {
            totalClaims: -1
        }
    },
    {
        $limit: 3
    }
]);