route = "Chennai - Salem - Coimbatore - Salem - Chennai"

cleaned_route = route.replace("-", "").replace(" ", "").lower()

left = 0
right = len(cleaned_route) - 1

is_palindrome = True

while left < right:

    if cleaned_route[left] != cleaned_route[right]:
        is_palindrome = False
        break

    left += 1
    right -= 1


print("Original Route:", route)

if is_palindrome:
    print("The delivery route is a palindrome.")
else:
    print("The delivery route is not a palindrome.")


route2 = "Chennai - Salem - Madurai"

cleaned_route2 = route2.replace("-", "").replace(" ", "").lower()

left = 0
right = len(cleaned_route2) - 1

is_palindrome = True

while left < right:

    if cleaned_route2[left] != cleaned_route2[right]:
        is_palindrome = False
        break

    left += 1
    right -= 1


print("\nOriginal Route:", route2)

if is_palindrome:
    print("The delivery route is a palindrome.")
else:
    print("The delivery route is not a palindrome.")