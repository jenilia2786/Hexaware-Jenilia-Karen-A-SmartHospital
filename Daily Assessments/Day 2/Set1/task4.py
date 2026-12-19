requests = [
    120, 150, 180, 200, 220, 250,
    300, 350, 400, 450, 500, 480,
    460, 430, 410, 390, 370, 350,
    330, 300, 280, 250, 200, 150
]

window_size = 3

current_sum = sum(requests[:window_size])
max_sum = current_sum
start_hour = 0

for i in range(window_size, len(requests)):
    current_sum = current_sum + requests[i] - requests[i - window_size]

    if current_sum > max_sum:
        max_sum = current_sum
        start_hour = i - window_size + 1

print("Requests per Hour:")
print(requests)

print("\nBusiest 3-Hour Window:")
print("Starting Hour:", start_hour)
print("Ending Hour:", start_hour + 2)
print("Total Requests:", max_sum)
print("Average Requests:", round(max_sum / window_size, 2))