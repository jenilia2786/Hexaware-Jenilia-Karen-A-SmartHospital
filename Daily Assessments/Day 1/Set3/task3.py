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

booked_slots = set()
double_bookings = []

for appointment in appointments:
    key = (appointment["patientId"], appointment["startTime"])
    if key in booked_slots:
        double_bookings.append(appointment)
    else:
        booked_slots.add(key)

print("Number of double bookings:", len(double_bookings))

for appointment in double_bookings:
    print(appointment["patientId"], "-", appointment["startTime"])
