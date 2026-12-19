import csv
import time

orders = []

with open("orders.csv", "r", newline="") as file:
    reader = csv.DictReader(file)
    for row in reader:
        row["amount"] = float(row["amount"])
        orders.append(row)
print("Total orders loaded:", len(orders))

# Bubble Sort - O(n^2)

def bubble_sort(order_list):
    data = order_list.copy()
    n = len(data)
    for i in range(n):
        for j in range(0, n - i - 1):
            if data[j]["amount"] < data[j + 1]["amount"]:
                data[j], data[j + 1] = data[j + 1], data[j]
    return data

# Merge Sort - O(n log n)

def merge_sort(order_list):
    if len(order_list) <= 1:
        return order_list
    middle = len(order_list) // 2
    left = merge_sort(order_list[:middle])
    right = merge_sort(order_list[middle:])
    return merge(left, right)

def merge(left, right):
    result = []
    i = 0
    j = 0
    while i < len(left) and j < len(right):
        if left[i]["amount"] >= right[j]["amount"]:
            result.append(left[i])
            i += 1
        else:
            result.append(right[j])
            j += 1
    result.extend(left[i:])
    result.extend(right[j:])
    return result

sample_amounts = [500, 200, 800, 300, 600]

print("\nBubble Sort Trace")
print("Original list:", sample_amounts)
trace_list = sample_amounts.copy()
for i in range(3):
    for j in range(len(trace_list) - i - 1):
        if trace_list[j] < trace_list[j + 1]:
            trace_list[j], trace_list[j + 1] = trace_list[j + 1], trace_list[j]
    print("Pass", i + 1, ":", trace_list)

test_orders = orders[:10000]

start = time.perf_counter()
bubble_result = bubble_sort(test_orders)
bubble_time = time.perf_counter() - start

start = time.perf_counter()
merge_result = merge_sort(test_orders)
merge_time = time.perf_counter() - start

start = time.perf_counter()
builtin_result = sorted(
    test_orders,
    key=lambda order: order["amount"],
    reverse=True
)
builtin_time = time.perf_counter() - start

print("\nNumber of orders sorted:", len(test_orders))

print("\nBubble Sort Time:", round(bubble_time, 6), "seconds")
print("Merge Sort Time:", round(merge_time, 6), "seconds")
print("Built-in Sort Time:", round(builtin_time, 6), "seconds")

print("\nTop 5 orders by amount:")
for order in builtin_result[:5]:
    print(order["orderId"], "-", order["amount"])
