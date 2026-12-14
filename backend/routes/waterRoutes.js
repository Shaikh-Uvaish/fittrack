
const express = require("express");
const router = express.Router();

const authMiddleware = require("../middleware/authMiddleware");
const { updateWater, getWater } = require("../controllers/waterController");

router.get("/", authMiddleware, getWater);
router.put("/", authMiddleware, updateWater);

module.exports = router;
