
// Task 5: Bank funds transfer using MongoDB transaction

const session = db.getMongo().startSession();

const bankDB = session.getDatabase("bank_db");

try {
    session.withTransaction(() => {

        const fromAccount = bankDB.accounts.findOne({
            account_id: 101
        });

        const toAccount = bankDB.accounts.findOne({
            account_id: 102
        });

        const amount = 1000;

        if (!fromAccount || !toAccount) {
            throw new Error("Account not found");
        }

        if (fromAccount.status !== "ACTIVE" ||
            toAccount.status !== "ACTIVE") {
            throw new Error("Account is inactive");
        }

        if (fromAccount.balance < amount) {
            throw new Error("Insufficient balance");
        }

        bankDB.accounts.updateOne(
            {
                account_id: 101,
                balance: { $gte: amount },
                status: "ACTIVE"
            },
            {
                $inc: { balance: -amount }
            }
        );

        bankDB.accounts.updateOne(
            {
                account_id: 102,
                status: "ACTIVE"
            },
            {
                $inc: { balance: amount }
            }
        );

        bankDB.transactions.insertMany([
            {
                account_id: 101,
                type: "DEBIT",
                amount: amount,
                date: new Date()
            },
            {
                account_id: 102,
                type: "CREDIT",
                amount: amount,
                date: new Date()
            }
        ]);

    }, {
        readConcern: { level: "snapshot" },
        writeConcern: { w: "majority" }
    });

    print("Transfer completed successfully");

}
catch (error) {
    print("Transfer failed: " + error.message);
}
finally {
    session.endSession();
}
