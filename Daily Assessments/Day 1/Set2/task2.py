import csv
import time

transactions = []

with open("transactions.csv", "r", newline="") as file:
    reader = csv.DictReader(file)

    for row in reader:
        row["amount"] = float(row["amount"])
        transactions.append(row)

print("Total transactions loaded:", len(transactions))

# Insertion Sort

def insertion_sort(transaction_list):
    data = transaction_list.copy()
    for i in range(1, len(data)):
        current = data[i]
        j = i - 1
        while j >= 0 and data[j]["postingDate"] > current["postingDate"]:
            data[j + 1] = data[j]
            j -= 1
        data[j + 1] = current
    return data

# Merge Sort

def merge_sort(transaction_list):
    if len(transaction_list) <= 1:
        return transaction_list
    middle = len(transaction_list) // 2
    left = merge_sort(transaction_list[:middle])
    right = merge_sort(transaction_list[middle:])
    return merge(left, right)

def merge(left, right):
    result = []
    i = 0
    j = 0
    while i < len(left) and j < len(right):
        if left[i]["postingDate"] <= right[j]["postingDate"]:
            result.append(left[i])
            i += 1
        else:
            result.append(right[j])
            j += 1
    result.extend(left[i:])
    result.extend(right[j:])
    return result

sample_transactions = transactions[:5000]

start = time.perf_counter()
insertion_result = insertion_sort(sample_transactions)
insertion_time = time.perf_counter() - start

start = time.perf_counter()
merge_result = merge_sort(sample_transactions)
merge_time = time.perf_counter() - start

print("Number of transactions sorted:", len(sample_transactions))
print("Insertion Sort Time:", round(insertion_time, 6), "seconds")
print("Merge Sort Time:", round(merge_time, 6), "seconds")

print("\nFirst 5 transactions after sorting:")
for transaction in merge_result[:5]:
    print(transaction["transactionId"], "-", transaction["postingDate"])

sample_dates = [
    {"transactionId": "TXN101", "postingDate": "2026-01-10 10:00:00"},
    {"transactionId": "TXN102", "postingDate": "2026-01-10 10:00:00"},
    {"transactionId": "TXN103", "postingDate": "2026-01-09 09:00:00"}
]

stable_result = merge_sort(sample_dates)

print("\nStability Example:")
for transaction in stable_result:
    print(transaction["transactionId"], "-", transaction["postingDate"])

