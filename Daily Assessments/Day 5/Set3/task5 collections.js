// Select database
db = db.getSiblingDB("HospitalClinicalDB");

// Remove existing collection if present
db.clinicalNotes.drop();

// Create collection with JSON Schema validation
db.createCollection("clinicalNotes", {
    validator: {
        $jsonSchema: {
            bsonType: "object",
            required: ["patientId", "diagnosis", "visitDate"],
            properties: {
                patientId: {
                    bsonType: "string"
                },
                diagnosis: {
                    bsonType: "string"
                },
                visitDate: {
                    bsonType: "date"
                },
                prescription: {
                    bsonType: "string"
                },
                notes: {
                    bsonType: "string"
                },
                observations: {
                    bsonType: "object"
                },
                followUp: {
                    bsonType: "array"
                }
            }
        }
    },
    validationLevel: "strict",
    validationAction: "error"
});

// Insert documents with two different structures
db.clinicalNotes.insertMany([
    {
        patientId: "P001",
        diagnosis: "Heart Disease",
        visitDate: ISODate("2026-12-10"),
        prescription: "Heart medication",
        notes: "Patient requires regular monitoring",
        observations: {
            bloodPressure: "130/85",
            heartRate: 82
        },
        followUp: ["ECG", "Cardiology review"]
    },
    {
        patientId: "P002",
        diagnosis: "Migraine",
        visitDate: ISODate("2026-12-11"),
        prescription: "Pain relief medication",
        notes: "Patient advised to rest"
    },
    {
        patientId: "P003",
        diagnosis: "Knee Pain",
        visitDate: ISODate("2026-12-12"),
        prescription: "Anti-inflammatory medication",
        notes: "Physiotherapy recommended",
        observations: {
            painLevel: 6,
            affectedArea: "Right Knee"
        }
    },
    {
        patientId: "P004",
        diagnosis: "Fever",
        visitDate: ISODate("2026-12-13"),
        prescription: "Paracetamol",
        notes: "Review if fever continues"
    }
]);

// Display all clinical notes
db.clinicalNotes.find();

// Query clinical notes by diagnosis
db.clinicalNotes.find({
    diagnosis: "Heart Disease"
});

// Query diagnosis containing the word 'Pain'
db.clinicalNotes.find({
    diagnosis: { $regex: "Pain", $options: "i" }
});

// Count documents
db.clinicalNotes.countDocuments();