
const Workout = require("../models/Workout");

// Add new workout
const addWorkout = async (req, res) => {
    try {
        const { workoutName, duration, calories, date } = req.body;

        if (!workoutName || !duration) {
            return res.status(400).json({
                message: "Workout name and duration are required"
            });
        }

        const workout = await Workout.create({
            user: req.user.id,
            workoutName,
            duration,
            calories: calories || 0,
            date: date || Date.now()
        });

        res.status(201).json({
            message: "Workout saved successfully",
            workout
        });

    } catch (error) {
        res.status(500).json({
            message: "Failed to save workout"
        });
    }
};

// Get logged-in user's workout history
const getWorkouts = async (req, res) => {
    try {
        const workouts = await Workout.find({
            user: req.user.id
        }).sort({ date: -1 });

        res.status(200).json({
            workouts
        });

    } catch (error) {
        res.status(500).json({
            message: "Failed to get workouts"
        });
    }
};

module.exports = { addWorkout, getWorkouts };
