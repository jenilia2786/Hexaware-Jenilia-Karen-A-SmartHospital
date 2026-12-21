const database = db.getSiblingDB("bank_db");

// Create sample accounts only when they do not already exist.
database.accounts.updateOne(
    { account_id: 101 },
    { $setOnInsert: { account_id: 101, account_holder: "Arun", balance: 10000, status: "ACTIVE" } },
    { upsert: true }
);

database.accounts.updateOne(
    { account_id: 102 },
    { $setOnInsert: { account_id: 102, account_holder: "Priya", balance: 5000, status: "ACTIVE" } },
    { upsert: true }
);

const session = db.getMongo().startSession();
const sessionDB = session.getDatabase("bank_db");

try {
    session.withTransaction(() => {
        const sender = sessionDB.accounts.findOne({ account_id: 101, status: "ACTIVE" });
        const receiver = sessionDB.accounts.findOne({ account_id: 102, status: "ACTIVE" });

        if (!sender || !receiver) {
            throw new Error("Account not found or inactive");
        }

        if (sender.balance < 1000) {
            throw new Error("Insufficient balance");
        }

        const debit = sessionDB.accounts.updateOne(
            { account_id: 101, balance: { $gte: 1000 }, status: "ACTIVE" },
            { $inc: { balance: -1000 } }
        );

        if (debit.modifiedCount !== 1) {
            throw new Error("Debit failed");
        }

        const credit = sessionDB.accounts.updateOne(
            { account_id: 102, status: "ACTIVE" },
            { $inc: { balance: 1000 } }
        );

        if (credit.modifiedCount !== 1) {
            throw new Error("Credit failed");
        }

        sessionDB.transactions.insertMany([
            { account_id: 101, type: "DEBIT", amount: 1000, date: new Date() },
            { account_id: 102, type: "CREDIT", amount: 1000, date: new Date() }
        ]);
    });

    print("Transfer completed successfully");
} catch (error) {
    print("Transfer failed: " + error.message);
} finally {
    session.endSession();
}

print("Updated account balances");
database.accounts.find(
    { account_id: { $in: [101, 102] } },
    { _id: 0 }
).forEach(printjson);

print("Transaction records");
database.transactions.find(
    { account_id: { $in: [101, 102] } },
    { _id: 0 }
).sort({ date: -1 }).limit(4).forEach(printjson);
