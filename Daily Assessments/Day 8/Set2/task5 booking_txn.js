const database = db.getSiblingDB("airline_db");

// Create the sample seat only when it does not already exist.
database.seats.updateOne(
    { seat_id: 1, flight_id: 101 },
    { $setOnInsert: { seat_id: 1, flight_id: 101, seat_no: "A1", status: "AVAILABLE" } },
    { upsert: true }
);

const session = db.getMongo().startSession();
const sessionDB = session.getDatabase("airline_db");

try {
    session.withTransaction(() => {
        const seat = sessionDB.seats.findOne({
            seat_id: 1,
            flight_id: 101,
            status: "AVAILABLE"
        });

        if (!seat) {
            throw new Error("Seat is not available");
        }

        const updateResult = sessionDB.seats.updateOne(
            { seat_id: 1, flight_id: 101, status: "AVAILABLE" },
            { $set: { status: "BOOKED" } }
        );

        if (updateResult.modifiedCount !== 1) {
            throw new Error("Seat booking failed");
        }

        sessionDB.bookings.insertOne({
            passenger_name: "Arun",
            flight_id: 101,
            seat_id: 1,
            fare: 4500,
            booking_date: new Date()
        });
    });

    print("Seat booked successfully");
} catch (error) {
    print("Booking failed: " + error.message);
} finally {
    session.endSession();
}

print("Seat status");
database.seats.find(
    { seat_id: 1, flight_id: 101 },
    { _id: 0 }
).forEach(printjson);

print("Booking details");
database.bookings.find(
    { flight_id: 101, seat_id: 1 },
    { _id: 0 }
).sort({ booking_date: -1 }).limit(3).forEach(printjson);
