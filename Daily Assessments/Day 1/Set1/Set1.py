import csv
import time
from datetime import datetime
from collections import deque

orders = []

with open("orders.csv", "r", newline="") as file:
    reader = csv.DictReader(file)
    for row in reader:
        row["amount"] = float(row["amount"])
        orders.append(row)
print("Total orders loaded:", len(orders))


# Task 1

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

print("\nTask 1: SEARCHING")
print("Search ID:", search_id)
print("Linear Search Result:", linear_result)
print("Binary Search Result:", binary_result)
print("Linear Search Time:", round(linear_time, 6), "seconds")
print("Binary Search Time:", round(binary_time, 6), "seconds")


# Task 2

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

print("\nTask 2: SORTING")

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

print("Number of orders sorted:", len(test_orders))
print("Bubble Sort Time:", round(bubble_time, 6), "seconds")
print("Merge Sort Time:", round(merge_time, 6), "seconds")
print("Built-in Sort Time:", round(builtin_time, 6), "seconds")

print("\nTop 5 orders by amount:")
for order in builtin_result[:5]:
    print(order["orderId"], "-", order["amount"])


# Task 3: 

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

print("\nTask 3: DUPLICATE ORDERS")
print("Number of duplicate orders:", len(duplicate_orders))
for order in duplicate_orders[:5]:
    print(order)


# Task 4: 

class MyStack:

    def __init__(self):
        self.items = []
    def push(self, item):
        self.items.append(item)
    def pop(self):
        if len(self.items) == 0:
            return None
        return self.items.pop()
    def display(self):
        print(self.items)

class MyQueue:

    def __init__(self):
        self.items = []
    def enqueue(self, item):
        self.items.append(item)
    def dequeue(self):
        if len(self.items) == 0:
            return None
        return self.items.pop(0)
    def display(self):
        print(self.items)

print("\nTask 4: STACK AND QUEUE")

my_stack = MyStack()
my_stack.push("Order amount changed to 500")
my_stack.push("Order address changed")
print("My Stack:")
my_stack.display()
print("Undo last edit:", my_stack.pop())
print("Stack after undo:")
my_stack.display()

my_queue = MyQueue()
my_queue.enqueue("ORD001")
my_queue.enqueue("ORD002")
my_queue.enqueue("ORD003")
print("\nMy Queue:")
my_queue.display()
print("Dispatched order:", my_queue.dequeue())
print("Queue after dispatch:")
my_queue.display()

print("\nBuilt-in Stack using List")
stack = []
stack.append("Order amount changed to 500")
stack.append("Order address changed")
print("Stack:", stack)
print("Undo last edit:", stack.pop())
print("Stack after undo:", stack)

print("\nBuilt-in Queue using Deque")
queue = deque()
queue.append("ORD001")
queue.append("ORD002")
queue.append("ORD003")
print("Queue:", list(queue))
print("Dispatched order:", queue.popleft())
print("Queue after dispatch:", list(queue))


# Task 5: 

def greedy_change(amount):
    denominations = [2000, 500, 200, 100, 50, 20, 10, 5, 2, 1]
    result = []
    for note in denominations:
        count = amount // note
        if count > 0:
            result.append((note, count))
            amount = amount % note
    return result


print("\nTask 5: GREEDY METHOD")
refund_amount = 2867
greedy_result = greedy_change(refund_amount)
print("Refund amount:", refund_amount)
print("Greedy result:")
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
