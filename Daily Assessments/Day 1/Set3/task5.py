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

# Dynamic Programming

appointment_slots = []

for appointment in appointments:
    appointment_slots.append((
        appointment["startTime"],
        appointment["endTime"]
    ))
appointment_slots.sort(key=lambda x: x[1])
n = len(appointment_slots)
dp = [0] * n
for i in range(n):
    dp[i] = 1
    for j in range(i):
        if appointment_slots[j][1] <= appointment_slots[i][0]:
            dp[i] = max(dp[i], dp[j] + 1)
dp_result = max(dp)

# Greedy Method

greedy_count = 0
last_end = ""
for start_time, end_time in appointment_slots:
    if start_time >= last_end:
        greedy_count += 1
        last_end = end_time

print("\nTask 5: MAXIMUM APPOINTMENTS")
print("Maximum Appointments using DP:", dp_result)
print("Appointments using Greedy:", greedy_count)