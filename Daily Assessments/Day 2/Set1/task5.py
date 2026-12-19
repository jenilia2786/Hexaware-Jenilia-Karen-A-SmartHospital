order_values = [100, 150, 200, 250, 300, 350, 400, 450, 500]

gift_card_value = 600

left = 0
right = len(order_values) - 1

pairs = []

while left < right:
    total = order_values[left] + order_values[right]

    if total == gift_card_value:
        pairs.append((order_values[left], order_values[right]))
        left += 1
        right -= 1

    elif total < gift_card_value:
        left += 1

    else:
        right -= 1

print("Order Values:", order_values)
print("Gift Card Value:", gift_card_value)

print("\nMatching Pairs:")

if pairs:
    for pair in pairs:
        print(pair[0], "+", pair[1], "=", gift_card_value)
else:
    print("No matching pairs found")