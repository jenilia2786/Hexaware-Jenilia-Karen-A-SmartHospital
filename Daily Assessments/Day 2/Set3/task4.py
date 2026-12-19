parcel_counts = [
    120, 150, 180, 200,
    250, 300, 350, 400,
    450, 500, 480, 460,
    430, 410, 390, 370,
    350, 330, 300, 280,
    250, 200, 180, 150
]

window_size = 4

current_sum = sum(parcel_counts[:window_size])
max_sum = current_sum
start_hour = 0

for i in range(window_size, len(parcel_counts)):

    current_sum = current_sum + parcel_counts[i] - parcel_counts[i - window_size]

    if current_sum > max_sum:
        max_sum = current_sum
        start_hour = i - window_size + 1


print("Hourly Parcel Counts:")
print(parcel_counts)

print("\nHighest Average 4-Hour Window:")
print("Starting Hour:", start_hour)
print("Ending Hour:", start_hour + 3)
print("Total Parcels:", max_sum)
print("Average Parcels:", round(max_sum / window_size, 2))