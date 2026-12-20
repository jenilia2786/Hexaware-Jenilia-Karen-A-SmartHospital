db = db.getSiblingDB("RetailInventoryMongo");

db.createCollection("reviews", {
    validator: {
        $jsonSchema: {
            bsonType: "object",
            required: [
                "reviewId",
                "sku",
                "customerName",
                "rating",
                "comment"
            ],
            properties: {
                reviewId: {
                    bsonType: "string"
                },
                sku: {
                    bsonType: "string"
                },
                customerName: {
                    bsonType: "string"
                },
                rating: {
                    bsonType: "int",
                    minimum: 1,
                    maximum: 5
                },
                comment: {
                    bsonType: "string"
                }
            }
        }
    },
    validationLevel: "strict",
    validationAction: "error"
});


db.reviews.insertMany([
    {
        reviewId: "R001",
        sku: "SKU001",
        customerName: "Arun",
        rating: NumberInt(5),
        comment: "Excellent laptop"
    },
    {
        reviewId: "R002",
        sku: "SKU002",
        customerName: "Priya",
        rating: NumberInt(4),
        comment: "Comfortable chair"
    },
    {
        reviewId: "R003",
        sku: "SKU003",
        customerName: "Rahul",
        rating: NumberInt(3),
        comment: "Good quality"
    },
    {
        reviewId: "R004",
        sku: "SKU004",
        customerName: "Divya",
        rating: NumberInt(5),
        comment: "Very useful product"
    },
    {
        reviewId: "R005",
        sku: "SKU005",
        customerName: "Kiran",
        rating: NumberInt(2),
        comment: "Needs improvement"
    },
    {
        reviewId: "R006",
        sku: "SKU006",
        customerName: "Sneha",
        rating: NumberInt(4),
        comment: "Good sound quality"
    },
    {
        reviewId: "R007",
        sku: "SKU007",
        customerName: "Vijay",
        rating: NumberInt(5),
        comment: "Works perfectly"
    },
    {
        reviewId: "R008",
        sku: "SKU008",
        customerName: "Anu",
        rating: NumberInt(3),
        comment: "Average product"
    },
    {
        reviewId: "R009",
        sku: "SKU009",
        customerName: "Ravi",
        rating: NumberInt(4),
        comment: "Informative book"
    },
    {
        reviewId: "R010",
        sku: "SKU010",
        customerName: "Meena",
        rating: NumberInt(2),
        comment: "Not satisfied"
    }
]);

db.reviews.find();

db.reviews.find({
    rating: { $gte: 4 }
});

db.reviews.updateOne(
    { reviewId: "R005" },
    {
        $set: {
            rating: NumberInt(4),
            comment: "Quality improved"
        }
    }
);

db.reviews.find({
    reviewId: "R005"
});

db.reviews.deleteOne({
    reviewId: "R010"
});

db.reviews.find().pretty();

db.reviews.countDocuments();
