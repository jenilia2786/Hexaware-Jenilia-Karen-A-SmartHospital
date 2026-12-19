claims_per_day = [
    80, 120, 150, 130, 90, 110, 140,
    160, 170, 80, 90, 120, 130, 150,
    70, 80, 110, 125, 140, 90
]

left = 0
max_length = 0
start_day = 0

for right in range(len(claims_per_day)):

    if claims_per_day[right] <= 100:
        left = right + 1

    current_length = right - left + 1

    if current_length > max_length:
        max_length = current_length
        start_day = left

print("Daily Claims:")
print(claims_per_day)

print("\nLongest Run of Consecutive Days:")
print("Number of Days:", max_length)
print("Starting Day:", start_day + 1)
print("Ending Day:", start_day + max_length)

print("\nEmpty Input Test:")

empty_claims = []

if not empty_claims:
    print("No claim data available")