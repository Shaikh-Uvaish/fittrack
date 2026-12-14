
const express = require("express");
const router = express.Router();

const authMiddleware = require("../middleware/authMiddleware");
const { addWorkout, getWorkouts } = require("../controllers/workoutController");

// Add workout
router.post("/", authMiddleware, addWorkout);

// Get workout history
router.get("/", authMiddleware, getWorkouts);

module.exports = router;
