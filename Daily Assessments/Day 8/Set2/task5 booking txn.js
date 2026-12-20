
// Task 5: Airline seat booking using MongoDB transaction

const session = db.getMongo().startSession();

const airlineDB = session.getDatabase("airline_db");

try {
    session.withTransaction(() => {

        const seat = airlineDB.seats.findOne({
            seat_id: 1,
            flight_id: 101
        });

        if (!seat) {
            throw new Error("Seat not found");
        }

        if (seat.status !== "AVAILABLE") {
            throw new Error("Seat is already booked");
        }

        const result = airlineDB.seats.updateOne(
            {
                seat_id: 1,
                flight_id: 101,
                status: "AVAILABLE"
            },
            {
                $set: { status: "BOOKED" }
            }
        );

        if (result.matchedCount !== 1) {
            throw new Error("Seat is not available");
        }

        airlineDB.bookings.insertOne({
            passenger_name: "Arun",
            flight_id: 101,
            seat_id: 1,
            fare: 4500,
            booking_date: new Date()
        });

    }, {
        readConcern: { level: "snapshot" },
        writeConcern: { w: "majority" }
    });

    print("Seat booked successfully");

}
catch (error) {
    print("Booking failed: " + error.message);
}
finally {
    session.endSession();
}
