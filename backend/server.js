const progressRoutes = require("./routes/progressRoutes");
const express = require("express");
const dotenv = require("dotenv");
const cors = require("cors");
const workoutRoutes = require("./routes/workoutRoutes");
const waterRoutes = require("./routes/waterRoutes");
// Load environment variables
dotenv.config();

const connectDB = require("./config/db");
const authRoutes = require("./routes/authRoutes");
const userRoutes = require("./routes/userRoutes");

const app = express();

// Middleware
app.use(cors());
app.use(express.json());
app.use("/api/progress", progressRoutes);
// Authentication routes
app.use("/api/auth", authRoutes);
app.use("/api/water", waterRoutes);

// User routes
app.use("/api/users", userRoutes);
app.use("/api/workouts", workoutRoutes);
// Test route
app.get("/", (req, res) => {
    res.send("FitTrack Backend is running!");
});

// Start server after database connection
const startServer = async () => {
    await connectDB();

    const PORT = process.env.PORT || 5000;

    app.listen(PORT, () => {
        console.log(`Server running on port ${PORT}`);
    });
};

startServer();
