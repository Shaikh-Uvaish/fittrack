
const User = require("../models/user");

// Get logged-in user's profile
const getProfile = async (req, res) => {
    try {
        const user = await User.findById(req.user.id);

        if (!user) {
            return res.status(404).json({
                message: "User not found"
            });
        }

        res.status(200).json({
            user
        });

    } catch (error) {
        res.status(500).json({
            message: "Failed to get profile"
        });
    }
};

// Update logged-in user's profile
const updateProfile = async (req, res) => {
    try {
        const { name, age, gender, height, weight } = req.body;

        const user = await User.findByIdAndUpdate(
            req.user.id,
            { name, age, gender, height, weight },
            { new: true, runValidators: true }
        );

        if (!user) {
            return res.status(404).json({
                message: "User not found"
            });
        }

        res.status(200).json({
            message: "Profile updated successfully",
            user
        });

    } catch (error) {
        res.status(500).json({
            message: "Profile update failed"
        });
    }
};

module.exports = { getProfile, updateProfile };
