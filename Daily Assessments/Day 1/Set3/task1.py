import csv
import random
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


def linear_search(patient_list, search_id):
    for patient in patient_list:
        if patient["patientId"] == search_id:
            return patient
    return None

def binary_search(patient_list, search_id):
    low = 0
    high = len(patient_list) - 1
    while low <= high:
        middle = (low + high) // 2
        if patient_list[middle]["patientId"] == search_id:
            return patient_list[middle]
        elif patient_list[middle]["patientId"] < search_id:
            low = middle + 1
        else:
            high = middle - 1
    return None

sorted_patients = sorted(patients, key=lambda x: x["patientId"])
search_ids = random.sample([p["patientId"] for p in patients], 1000)

start = time.perf_counter()

for patient_id in search_ids:
    linear_search(patients, patient_id)
linear_time = time.perf_counter() - start

start = time.perf_counter()

for patient_id in search_ids:
    binary_search(sorted_patients, patient_id)
binary_time = time.perf_counter() - start

print("Number of lookups:", len(search_ids))
print("Linear Search Time:", round(linear_time, 6), "seconds")
print("Binary Search Time:", round(binary_time, 6), "seconds")
