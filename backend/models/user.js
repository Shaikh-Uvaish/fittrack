
const mongoose = require("mongoose");

// User schema defines the structure of user data
const userSchema = new mongoose.Schema(
    {
        name: {
            type: String,
            required: true,
            trim: true
        },

        email: {
            type: String,
            required: true,
            unique: true,
            lowercase: true,
            trim: true
        },

        // Password will be stored as a hashed value
        password: {
            type: String,
            required: true,
            select: false
        },

        age: {
            type: Number,
            default: null
        },

        gender: {
            type: String,
            default: null
        },

        height: {
            type: Number,
            default: null
        },

        weight: {
            type: Number,
            default: null
        }
    },
    {
        timestamps: true
    }
);

// Create and export User model
const User = mongoose.model("User", userSchema);

module.exports = User;
