const database = db.getSiblingDB("bank_loan_db");

// Sample data
if (database.branches.countDocuments() === 0) {
    database.branches.insertMany([
        { branch_id: 1, branch_name: "Chennai Main", region: "South" },
        { branch_id: 2, branch_name: "Coimbatore Branch", region: "West" },
        { branch_id: 3, branch_name: "Madurai Branch", region: "South" }
    ]);
}

if (database.customers.countDocuments() === 0) {
    database.customers.insertMany([
        { customer_id: 1, customer_name: "Arun", phone: "9876500001" },
        { customer_id: 2, customer_name: "Priya", phone: "9876500002" },
        { customer_id: 3, customer_name: "Kumar", phone: "9876500003" }
    ]);
}

if (database.loans.countDocuments() === 0) {
    database.loans.insertMany([
        { loan_id: 201, customer_id: 1, branch_id: 1, loan_amount: 500000, interest_rate: 9.5, loan_date: new Date("2026-01-15"), overdue_installments: 4 },
        { loan_id: 202, customer_id: 2, branch_id: 2, loan_amount: 300000, interest_rate: 8.75, loan_date: new Date("2026-03-10"), overdue_installments: 1 },
        { loan_id: 203, customer_id: 1, branch_id: 2, loan_amount: 200000, interest_rate: 10.0, loan_date: new Date("2026-05-20"), overdue_installments: 0 }
    ]);
}

if (database.repayments.countDocuments() === 0) {
    database.repayments.insertMany([
        { repayment_id: 1, loan_id: 201, repayment_amount: 25000, repayment_date: new Date("2026-04-15") },
        { repayment_id: 2, loan_id: 201, repayment_amount: 25000, repayment_date: new Date("2026-06-15") },
        { repayment_id: 3, loan_id: 202, repayment_amount: 15000, repayment_date: new Date("2026-11-10") }
    ]);
}

print("Query 1: Loans with customer details");
database.loans.aggregate([
    {
        $lookup: {
            from: "customers",
            localField: "customer_id",
            foreignField: "customer_id",
            as: "customer_details"
        }
    },
    {
        $unwind: {
            path: "$customer_details",
            preserveNullAndEmptyArrays: true
        }
    },
    {
        $project: {
            _id: 0,
            loan_id: 1,
            customer_id: 1,
            customer_name: "$customer_details.customer_name",
            phone: "$customer_details.phone",
            branch_id: 1,
            loan_amount: 1,
            interest_rate: 1,
            overdue_installments: 1
        }
    }
]).forEach(printjson);

print("Query 2: Loans with repayment records");
database.loans.aggregate([
    {
        $lookup: {
            from: "repayments",
            localField: "loan_id",
            foreignField: "loan_id",
            as: "repayment_records"
        }
    },
    {
        $project: {
            _id: 0,
            loan_id: 1,
            customer_id: 1,
            loan_amount: 1,
            repayment_records: 1
        }
    }
]).forEach(printjson);

print("Query 3: Latest repayment for each loan");
database.loans.aggregate([
    {
        $lookup: {
            from: "repayments",
            let: { loanId: "$loan_id" },
            pipeline: [
                {
                    $match: {
                        $expr: {
                            $eq: ["$loan_id", "$$loanId"]
                        }
                    }
                },
                { $sort: { repayment_date: -1 } },
                { $limit: 1 },
                { $project: { _id: 0 } }
            ],
            as: "latest_repayment"
        }
    },
    {
        $project: {
            _id: 0,
            loan_id: 1,
            customer_id: 1,
            loan_amount: 1,
            latest_repayment: { $arrayElemAt: ["$latest_repayment", 0] }
        }
    }
]).forEach(printjson);
