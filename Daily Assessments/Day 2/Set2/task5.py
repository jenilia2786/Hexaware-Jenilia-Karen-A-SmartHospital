claims_region1 = [101, 105, 108, 112, 115]
claims_region2 = [102, 104, 108, 110, 120]

merged_claims = []

i = 0
j = 0

while i < len(claims_region1) and j < len(claims_region2):

    if claims_region1[i] <= claims_region2[j]:
        merged_claims.append(claims_region1[i])
        i += 1

    else:
        merged_claims.append(claims_region2[j])
        j += 1


while i < len(claims_region1):
    merged_claims.append(claims_region1[i])
    i += 1


while j < len(claims_region2):
    merged_claims.append(claims_region2[j])
    j += 1


print("Region 1 Claims:", claims_region1)
print("Region 2 Claims:", claims_region2)

print("\nMerged Sorted Claim List:")
print(merged_claims)


print("\nEmpty Input Test:")

empty_list = []
print("Merged Result:", empty_list)


print("\nDuplicate Test:")

duplicate_list1 = [101, 102, 102]
duplicate_list2 = [102, 103, 103]

i = 0
j = 0
result = []

while i < len(duplicate_list1) and j < len(duplicate_list2):

    if duplicate_list1[i] <= duplicate_list2[j]:
        result.append(duplicate_list1[i])
        i += 1
    else:
        result.append(duplicate_list2[j])
        j += 1

result.extend(duplicate_list1[i:])
result.extend(duplicate_list2[j:])

print("Merged List:", result)