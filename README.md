# FitTrack 🏋️

**FitTrack** is a fitness tracking application built with Flutter and Node.js. It helps users manage their fitness activities, track workouts, monitor progress, and maintain daily water intake.

## 🚀 Project Overview

FitTrack includes:

- **Authentication:** User registration and login with JWT authentication.
- **User Profile:** View and update personal fitness details.
- **Workout Tracking:** Save workouts and view workout history.
- **Progress Dashboard:** Track total workouts, workout duration, calories burned, and current streak.
- **Water Tracker:** Monitor and update daily water intake.
- **FitAI:** AI fitness assistant interface with Gemini API integration (API key currently disabled).

## 🛠️ Tech Stack

**Frontend**
- Flutter
- Dart
- Material UI

**Backend**
- Node.js
- Express.js
- MongoDB Atlas
- Mongoose
- JWT Authentication
- bcryptjs

**Other Tools**
- Thunder Client
- Git & GitHub

## 📂 Project Structure

```text
FitTrack/
├── lib/
│   ├── screens/
│   ├── services/
│   └── ...
│
├── backend/
│   ├── config/
│   ├── controllers/
│   ├── middleware/
│   ├── models/
│   ├── routes/
│   ├── server.js
│   └── package.json
│
└── README.md
```

## ✅ Development Progress

| Feature | Status |
|---|---|
| Flutter UI | Completed |
| User Registration & Login | Completed |
| JWT Authentication | Completed |
| User Profile Integration | Completed |
| Workout Backend Integration | Completed |
| Workout History | Completed |
| Progress Dashboard Integration | Completed |
| Water Tracker Integration | Completed |
| FitAI Interface | Implemented |
| Core API Testing | Completed |
| Backend Security Review | Pending |
| Flutter End-to-End Testing | Pending |
| Backend Deployment | Pending |

## 🔐 Backend API Testing

Core API testing has been performed using Thunder Client.

Verified:
- User registration and login.
- Missing and invalid JWT rejection.
- Authenticated profile access and updates.
- Workout creation and retrieval.
- User data isolation.
- Progress data retrieval.
- Water intake retrieval and updates.

## 🔮 Upcoming Work

- Backend security and input validation review.
- Complete Flutter end-to-end testing.
- Deploy the Node.js backend.
- Production testing and bug fixes.
- Final project documentation.

---

**Project Status:** Active Development

**Developer:** Uvaish Shaikh
