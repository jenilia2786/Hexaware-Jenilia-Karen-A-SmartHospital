parcels = {
    "TRK101": "Chennai",
    "TRK102": "Coimbatore",
    "TRK103": "Madurai",
    "TRK104": "Trichy",
    "TRK105": "Salem"
}

scanned_parcels = [
    ("TRK101", "Chennai"),
    ("TRK102", "Coimbatore"),
    ("TRK103", "Madurai"),
    ("TRK101", "Chennai"),
    ("TRK104", "Trichy"),
    ("TRK102", "Coimbatore"),
    ("TRK101", "Salem")
]

hub_scans = set()

print("Parcel Tracking Details:\n")

for tracking_number, hub in scanned_parcels:

    key = (tracking_number, hub)

    if key in hub_scans:
        print(tracking_number, "scanned twice at", hub)
    else:
        hub_scans.add(key)
        print(tracking_number, "scanned at", hub)


print("\nParcel Lookup:")

search_id = "TRK103"

if search_id in parcels:
    print("Tracking Number:", search_id)
    print("Current Hub:", parcels[search_id])
else:
    print("Parcel Not Found")