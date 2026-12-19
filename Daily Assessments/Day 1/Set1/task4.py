import csv
from collections import deque

orders = []

with open("orders.csv", "r", newline="") as file:
    reader = csv.DictReader(file)
    for row in reader:
        row["amount"] = float(row["amount"])
        orders.append(row)
print("Total orders loaded:", len(orders))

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

my_stack = MyStack()
my_stack.push("Order amount changed to 500")
my_stack.push("Order address changed")
print("\nMy Stack:")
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
