import csv
# import time
# from datetime import datetime
# from collections import deque

orders = []

with open("orders.csv", "r", newline="") as file:
    reader = csv.DictReader(file)
    for row in reader:
        row["amount"] = float(row["amount"])
        orders.append(row)
print("Total orders loaded:", len(orders))

def greedy_change(amount):
    denominations = [2000, 500, 200, 100, 50, 20, 10, 5, 2, 1]
    result = []
    for note in denominations:
        count = amount // note
        if count > 0:
            result.append((note, count))
            amount = amount % note
    return result

refund_amount = 2867
greedy_result = greedy_change(refund_amount)
print("\nRefund amount:", refund_amount)
print("\nGreedy result:")
for note, count in greedy_result:
    print(note, "x", count)

def minimum_coins(amount, denominations):
    dp = [float("inf")] * (amount + 1)
    dp[0] = 0
    for value in range(1, amount + 1):
        for coin in denominations:
            if coin <= value:
                dp[value] = min(
                    dp[value],
                    dp[value - coin] + 1
                )
    return dp[amount]

denominations = [1, 3, 4]
amount = 6
greedy_count = 0
remaining = amount

for coin in sorted(denominations, reverse=True):
    count = remaining // coin
    greedy_count += count
    remaining = remaining % coin

dp_count = minimum_coins(amount, denominations)

print("\nGreedy Failure Example")
print("Denominations:", denominations)
print("Amount:", amount)
print("Greedy number of coins:", greedy_count)
print("Dynamic Programming minimum coins:", dp_count)
