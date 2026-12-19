import csv
import random
import time
from datetime import datetime, timedelta
from collections import deque

transactions = []

with open("transactions.csv", "r", newline="") as file:
    reader = csv.DictReader(file)

    for row in reader:
        row["amount"] = float(row["amount"])
        transactions.append(row)

print("Total transactions loaded:", len(transactions))

# Divide and Conquer to find minimum and maximum

def find_min_max(amounts):
    if len(amounts) == 1:
        return amounts[0], amounts[0]
    if len(amounts) == 2:
        if amounts[0] < amounts[1]:
            return amounts[0], amounts[1]
        else:
            return amounts[1], amounts[0]
    middle = len(amounts) // 2
    left_min, left_max = find_min_max(amounts[:middle])
    right_min, right_max = find_min_max(amounts[middle:])
    minimum = min(left_min, right_min)
    maximum = max(left_max, right_max)
    return minimum, maximum

amounts = [transaction["amount"] for transaction in transactions]

start = time.perf_counter()
minimum, maximum = find_min_max(amounts)
divide_time = time.perf_counter() - start

print("Divide and Conquer Minimum:", minimum)
print("Divide and Conquer Maximum:", maximum)
print("Divide and Conquer Time:", round(divide_time, 6), "seconds")

# Brute Force Method

start = time.perf_counter()

brute_minimum = amounts[0]
brute_maximum = amounts[0]

for amount in amounts:
    if amount < brute_minimum:
        brute_minimum = amount
    if amount > brute_maximum:
        brute_maximum = amount

brute_time = time.perf_counter() - start

print("\nBrute Force Minimum:", brute_minimum)
print("Brute Force Maximum:", brute_maximum)
print("Brute Force Time:", round(brute_time, 6), "seconds")

