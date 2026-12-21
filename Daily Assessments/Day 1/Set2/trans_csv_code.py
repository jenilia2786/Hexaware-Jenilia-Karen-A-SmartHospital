
import csv
import random
from datetime import datetime, timedelta
random.seed(10)

if True:
    with open("transactions.csv", "w", newline="") as file:
        fields = ["transactionId", "accountId", "amount", "merchant", "postingDate"]
        writer = csv.DictWriter(file, fieldnames=fields)
        writer.writeheader()

        start_date = datetime(2026, 1, 1)
        transactions = []

        for i in range(100000):
            transaction = {
                "transactionId": "TXN" + str(i + 1).zfill(6),
                "accountId": "ACC" + str(random.randint(1000, 9999)),
                "amount": round(random.uniform(100, 50000), 2),
                "merchant": random.choice(["Amazon", "Walmart", "Reliance", "Flipkart", "DMart"]),
                "postingDate": (start_date + timedelta(seconds=random.randint(0, 86400 * 30))).strftime("%Y-%m-%d %H:%M:%S")
            }
            transactions.append(transaction)

        for i in range(10):
            duplicate = transactions[i].copy()
            duplicate["transactionId"] = "DUP" + str(i + 1).zfill(3)
            duplicate["postingDate"] = (
                datetime.strptime(duplicate["postingDate"], "%Y-%m-%d %H:%M:%S")
                + timedelta(seconds=30)
            ).strftime("%Y-%m-%d %H:%M:%S")
            transactions.append(duplicate)

        writer.writerows(transactions)