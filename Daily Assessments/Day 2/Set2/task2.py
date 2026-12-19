claims = [
    ("POL101", "2026-10-10"),
    ("POL102", "2026-10-11"),
    ("POL103", "2026-10-12"),
    ("POL101", "2026-10-10"),
    (" pol102 ", "2026-10-11"),
    ("POL104", "2026-10-13"),
    ("pol103", "2026-10-12")
]

claim_hash = {}

def normalize(value):
    return "".join(value.lower().split())


def check_duplicate(policy, date):
    key = (normalize(policy), normalize(date))

    if key in claim_hash:
        return True

    claim_hash[key] = True
    return False


print("Claim Duplicate Detection:\n")

for policy, date in claims:
    if check_duplicate(policy, date):
        print(policy, date, "- Duplicate Claim")
    else:
        print(policy, date, "- New Claim")


print("\nEmpty Input Test:")

empty_claims = []

if not empty_claims:
    print("No claims available")


print("\nDuplicate Test:")

print("POL101, 2026-10-10:", check_duplicate("POL101", "2026-10-10"))

print("\nHashing handles collisions internally using the dictionary's collision resolution mechanism.")