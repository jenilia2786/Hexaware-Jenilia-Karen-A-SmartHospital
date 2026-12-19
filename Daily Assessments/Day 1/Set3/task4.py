import csv

patients = []

with open("patients.csv", "r", newline="") as file:
    reader = csv.DictReader(file)
    for row in reader:
        row["age"] = int(row["age"])
        patients.append(row)
appointments = []

with open("appointments.csv", "r", newline="") as file:
    reader = csv.DictReader(file)
    for row in reader:
        row["urgency"] = int(row["urgency"])
        appointments.append(row)
print("Total patients loaded:", len(patients))
print("Total appointments loaded:", len(appointments))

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

walk_in_queue = MyQueue()
walk_in_queue.enqueue("P00001")
walk_in_queue.enqueue("P00002")
walk_in_queue.enqueue("P00003")

print("Walk-in Queue:")
walk_in_queue.display()
print("Next Patient:", walk_in_queue.dequeue())

recent_patients = MyStack()
recent_patients.push("P00001")
recent_patients.push("P00002")
recent_patients.push("P00003")

print("\nRecent Patients Stack:")
recent_patients.display()
print("Recently Viewed Patient:", recent_patients.pop())
