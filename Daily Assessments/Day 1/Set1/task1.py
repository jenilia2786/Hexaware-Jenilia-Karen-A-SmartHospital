import csv
import time

orders = []

with open("orders.csv", "r", newline="") as file:
    reader = csv.DictReader(file)
    for row in reader:
        row["amount"] = float(row["amount"])
        orders.append(row)
print("Total orders loaded:", len(orders))


def linear_search(order_list, search_id):
    for order in order_list:
        if order["orderId"] == search_id:
            return order
    return None


def binary_search(order_list, search_id):
    low = 0
    high = len(order_list) - 1
    while low <= high:
        middle = (low + high) // 2
        if order_list[middle]["orderId"] == search_id:
            return order_list[middle]
        elif order_list[middle]["orderId"] < search_id:
            low = middle + 1
        else:
            high = middle - 1
    return None

sorted_orders = sorted(orders, key=lambda order: order["orderId"])
search_id = sorted_orders[-1]["orderId"]

start = time.perf_counter()
for i in range(1000):
    linear_result = linear_search(orders, search_id)
linear_time = time.perf_counter() - start

start = time.perf_counter()
for i in range(1000):
    binary_result = binary_search(sorted_orders, search_id)
binary_time = time.perf_counter() - start


print("Search ID:", search_id)
print("Linear Search Result:", linear_result)
print("Binary Search Result:", binary_result)
print("Linear Search Time:", round(linear_time, 6), "seconds")
print("Binary Search Time:", round(binary_time, 6), "seconds")
