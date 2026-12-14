
const Workout = require("../models/Workout");

// Get user's fitness progress
const getProgress = async (req, res) => {
    try {
        const workouts = await Workout.find({
            user: req.user.id
        });

        const totalWorkouts = workouts.length;

        const totalDuration = workouts.reduce(
            (total, workout) => total + workout.duration, 0
        );

        const totalCalories = workouts.reduce(
            (total, workout) => total + workout.calories, 0
        );

        // Calculate workout streak using unique workout dates
        const workoutDates = [...new Set(
            workouts.map(workout =>
                new Date(workout.date).toISOString().split("T")[0]
            )
        )].sort().reverse();

        let currentStreak = 0;

        if (workoutDates.length > 0) {
            const today = new Date();
            today.setHours(0, 0, 0, 0);

            const latestDate = new Date(workoutDates[0] + "T00:00:00");

            const daysDifference = Math.floor(
                (today - latestDate) / (1000 * 60 * 60 * 24)
            );

            if (daysDifference <= 1) {
                currentStreak = 1;

                for (let i = 1; i < workoutDates.length; i++) {
                    const previous = new Date(
                        workoutDates[i - 1] + "T00:00:00"
                    );

                    const current = new Date(
                        workoutDates[i] + "T00:00:00"
                    );

                    const difference = Math.floor(
                        (previous - current) / (1000 * 60 * 60 * 24)
                    );

                    if (difference === 1) {
                        currentStreak++;
                    } else {
                        break;
                    }
                }
            }
        }

        res.status(200).json({
            totalWorkouts,
            totalDuration,
            totalCalories,
            currentStreak
        });

    } catch (error) {
        res.status(500).json({
            message: "Failed to get progress"
        });
    }
};

module.exports = { getProgress };
