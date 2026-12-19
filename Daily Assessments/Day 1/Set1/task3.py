import csv
import time
from datetime import datetime

orders = []

with open("orders.csv", "r", newline="") as file:
    reader = csv.DictReader(file)
    for row in reader:
        row["amount"] = float(row["amount"])
        orders.append(row)
print("Total orders loaded:", len(orders))

seen_orders = set()
duplicate_orders = []

for order in orders:
    order_time = datetime.strptime(
        order["createdAt"],
        "%Y-%m-%d %H:%M:%S"
    )
    minute = order_time.strftime("%Y-%m-%d %H:%M")
    key = (order["customerId"], order["amount"], minute)
    if key in seen_orders:
        duplicate_orders.append(order)
    else:
        seen_orders.add(key)

print("Number of duplicate orders:", len(duplicate_orders))
for order in duplicate_orders[:5]:
    print(order)
