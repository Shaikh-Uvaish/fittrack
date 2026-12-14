
const Water = require("../models/Water");

// Get or update today's water intake
const updateWater = async (req, res) => {
    try {
        const { glasses } = req.body;

        if (!Number.isInteger(glasses) || glasses < 0 || glasses > 50) {
            return res.status(400).json({
                message: "Invalid water intake"
            });
        }

        const date = new Date().toISOString().split("T")[0];

        const water = await Water.findOneAndUpdate(
            { user: req.user.id, date },
            { $set: { glasses } },
            { new: true, upsert: true, runValidators: true }
        );

        res.status(200).json({
            message: "Water intake updated",
            water
        });

    } catch (error) {
        res.status(500).json({
            message: "Failed to update water intake"
        });
    }
};

const getWater = async (req, res) => {
    try {
        const date = new Date().toISOString().split("T")[0];

        const water = await Water.findOne({
            user: req.user.id,
            date
        });

        res.status(200).json({
            glasses: water ? water.glasses : 0
        });

    } catch (error) {
        res.status(500).json({
            message: "Failed to get water intake"
        });
    }
};

module.exports = { updateWater, getWater };
