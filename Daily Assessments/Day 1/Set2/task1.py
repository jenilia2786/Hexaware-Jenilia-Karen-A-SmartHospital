import csv
import random

transactions = []

with open("transactions.csv", "r", newline="") as file:
    reader = csv.DictReader(file)

    for row in reader:
        row["amount"] = float(row["amount"])
        transactions.append(row)

print("Total transactions loaded:", len(transactions))


def binary_search(transaction_ids, search_id):
    low = 0
    high = len(transaction_ids) - 1
    comparisons = 0
    while low <= high:
        middle = (low + high) // 2
        comparisons += 1
        if transaction_ids[middle] == search_id:
            return comparisons
        elif transaction_ids[middle] < search_id:
            low = middle + 1
        else:
            high = middle - 1
    return comparisons

transaction_ids = sorted([row["transactionId"] for row in transactions if row["transactionId"].startswith("TXN")])
best_id = transaction_ids[len(transaction_ids) // 2]
average_comparisons = 0

for i in range(100):
    search_id = random.choice(transaction_ids)
    average_comparisons += binary_search(transaction_ids, search_id)

average_comparisons = average_comparisons / 100
worst_comparisons = binary_search(transaction_ids, "TXN999999")

print("Total transaction IDs:", len(transaction_ids))
print("Best case comparisons:", binary_search(transaction_ids, best_id))
print("Average case comparisons:", round(average_comparisons, 2))
print("Worst case comparisons:", worst_comparisons)

print("Linear Search Best Case:", 1)
print("Linear Search Average Case:", (len(transaction_ids) + 1) // 2)
print("Linear Search Worst Case:", len(transaction_ids))
