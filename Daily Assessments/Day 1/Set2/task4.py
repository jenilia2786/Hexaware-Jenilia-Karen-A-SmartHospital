import csv
from collections import deque

transactions = []

with open("transactions.csv", "r", newline="") as file:
    reader = csv.DictReader(file)

    for row in reader:
        row["amount"] = float(row["amount"])
        transactions.append(row)

print("Total transactions loaded:", len(transactions))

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

review_queue = MyQueue()
review_queue.enqueue("TXN001")
review_queue.enqueue("TXN002")
review_queue.enqueue("TXN003")

print("Manual Review Queue:")
review_queue.display()
print("Reviewed transaction:", review_queue.dequeue())
print("Queue after review:")
review_queue.display()

adjustment_stack = MyStack()
adjustment_stack.push("Added 500 to account")
adjustment_stack.push("Deducted 200 from account")

print("\nAdjustment Stack:")
adjustment_stack.display()
print("Reverse last adjustment:", adjustment_stack.pop())
print("Stack after reversing:")
adjustment_stack.display()

# Built-in Queue and Stack

print("\nBuilt-in Queue using Deque")

queue = deque()
queue.append("TXN001")
queue.append("TXN002")
queue.append("TXN003")
print("Queue:", list(queue))
print("Reviewed transaction:", queue.popleft())
print("Queue after review:", list(queue))


print("\nBuilt-in Stack using List")

stack = []
stack.append("Added 500 to account")
stack.append("Deducted 200 from account")
print("Stack:", stack)
print("Reverse last adjustment:", stack.pop())
print("Stack after reversing:", stack)