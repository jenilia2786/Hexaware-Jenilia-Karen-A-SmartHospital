import csv
from datetime import datetime

transactions = []

with open("transactions.csv", "r", newline="") as file:
    reader = csv.DictReader(file)

    for row in reader:
        row["amount"] = float(row["amount"])
        transactions.append(row)

print("Total transactions loaded:", len(transactions))


seen_transactions = {}
duplicate_transactions = []

for transaction in transactions:
    key = (
        transaction["accountId"],
        transaction["amount"],
        transaction["merchant"]
    )

    transaction_time = datetime.strptime(
        transaction["postingDate"],
        "%Y-%m-%d %H:%M:%S"
    )

    if key in seen_transactions:
        previous_time = seen_transactions[key]

        difference = abs((transaction_time - previous_time).total_seconds())

        if difference <= 60:
            duplicate_transactions.append(transaction)

    seen_transactions[key] = transaction_time

print("Number of duplicate postings:", len(duplicate_transactions))

for transaction in duplicate_transactions[:5]:
    print(transaction)
