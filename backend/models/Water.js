
const mongoose = require("mongoose");

const waterSchema = new mongoose.Schema({
    user: {
        type: mongoose.Schema.Types.ObjectId,
        ref: "User",
        required: true
    },
    date: {
        type: String,
        required: true
    },
    glasses: {
        type: Number,
        default: 0
    }
});

waterSchema.index({ user: 1, date: 1 }, { unique: true });

module.exports = mongoose.model("Water", waterSchema);
