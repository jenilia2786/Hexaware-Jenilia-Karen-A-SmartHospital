import csv
import time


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

# Selection Sort

def selection_sort(appointment_list):
    data = appointment_list.copy()
    swaps = 0

    for i in range(len(data)):
        min_index = i
        for j in range(i + 1, len(data)):
            if (data[j]["urgency"], data[j]["arrivalTime"]) < (data[min_index]["urgency"], data[min_index]["arrivalTime"]):
                min_index = j
        if min_index != i:
            data[i], data[min_index] = data[min_index], data[i]
            swaps += 1
    return data, swaps

# Quick Sort

def quick_sort(data, low, high):
    if low < high:
        pivot = data[high]
        pivot_value = (pivot["urgency"], pivot["arrivalTime"])
        i = low - 1
        for j in range(low, high):
            current_value = (data[j]["urgency"], data[j]["arrivalTime"])
            if current_value <= pivot_value:
                i += 1
                data[i], data[j] = data[j], data[i]
        data[i + 1], data[high] = data[high], data[i + 1]
        position = i + 1
        quick_sort(data, low, position - 1)
        quick_sort(data, position + 1, high)

start = time.perf_counter()
selection_result, selection_swaps = selection_sort(appointments)
selection_time = time.perf_counter() - start

quick_result = appointments.copy()

start = time.perf_counter()
quick_sort(quick_result, 0, len(quick_result) - 1)
quick_time = time.perf_counter() - start

print("Number of appointments:", len(appointments))
print("Selection Sort Swaps:", selection_swaps)
print("Selection Sort Time:", round(selection_time, 6), "seconds")
print("Quick Sort Time:", round(quick_time, 6), "seconds")

print("\nFirst 5 Sorted Appointments:")

for appointment in quick_result[:5]:
    print(appointment["appointmentId"], appointment["urgency"], appointment["arrivalTime"])
