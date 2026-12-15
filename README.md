# 🏋️ FitTrack — Full-Stack Fitness Tracking Application

\<p align="center">
&#x20; \<strong>Track Your Workouts. Monitor Your Progress. Stay Consistent.\</strong>
\</p>

\<p align="center">
&#x20; A full-stack fitness tracking application built with Flutter, Node.js, Express.js, and MongoDB.
\</p>

\<p align="center">
&#x20; \<a href="[https://fittrack-uv.netlify.app](https://fittrack-uv.netlify.app)">🌐 Live Demo\</a> •
&#x20; \<a href="[https://github.com/Shaikh-Uvaish/fittrack](https://github.com/Shaikh-Uvaish/fittrack)">💻 Source Code\</a>
\</p>

---

## 📌 About the Project

**FitTrack** is a fitness tracking application designed to help users manage their fitness activities through a personalized platform.

Built with Flutter and powered by a custom Node.js REST API, the application provides user authentication, workout management, fitness progress monitoring, and daily water intake tracking.

The project focuses on practical full-stack development, API integration, database management, and secure user-specific data handling.

## ✨ Key Features

- 🔐 **Authentication** — User registration and login with JWT-based authentication.
- 👤 **Profile Management** — Manage personal fitness profile information.
- 🏃 **Workout Tracking** — Add workouts and maintain workout history.
- 📊 **Progress Monitoring** — View workout statistics, calories burned, duration, and activity streaks.
- 💧 **Water Tracking** — Record and maintain daily water intake.
- 👥 **Personalized Accounts** — Individual users have their own fitness data.

## 🛠️ Tech Stack

| Category       | Technologies        |
| -------------- | ------------------- |
| Frontend       | Flutter, Dart       |
| Backend        | Node.js, Express.js |
| Database       | MongoDB, Mongoose   |
| Authentication | JWT, bcryptjs       |
| API Testing    | Thunder Client      |
| Deployment     | Netlify, Render     |

## 🏗️ Application Architecture

```text
          Flutter Frontend
                 |
                 | REST API
                 |
          Express.js Server
                 |
          Authentication
             (JWT)
                 |
              Mongoose
                 |
            MongoDB
```

The frontend communicates with the backend through RESTful APIs. Protected endpoints verify JWT tokens before accessing user-specific resources.

## 🌐 Live Deployment

| Component            | Link                                                             |
| -------------------- | ---------------------------------------------------------------- |
| 🌐 Web Application   | [FitTrack](https://fittrack-uv.netlify.app)                      |
| ⚙️ Backend API       | [Render API](https://fittrack-api-eqbw.onrender.com)             |
| 💻 GitHub Repository | [FitTrack Repository](https://github.com/Shaikh-Uvaish/fittrack) |

> **Note:** The backend uses Render's free-tier hosting, so the first request after inactivity may take some time to respond.

## 🚀 Getting Started

Follow these steps to run FitTrack locally.

### Prerequisites

- Flutter SDK and Dart
- Node.js and npm
- MongoDB Atlas account or local MongoDB instance
- Android Studio or VS Code

### 1️⃣ Clone the Repository

```bash
git clone https://github.com/Shaikh-Uvaish/fittrack.git
cd fittrack
```

### 2️⃣ Setup the Backend

```bash
cd backend
npm install
```

Create a `.env` file inside the `backend` directory:

```env
PORT=5000
MONGO_URI=your_mongodb_connection_string
JWT_SECRET=your_secure_jwt_secret
```

Start the backend server:

```bash
npm run dev
```

The backend will be available at:

```text
http://localhost:5000
```

### 3️⃣ Setup the Flutter Application

Open a new terminal in the project root:

```bash
flutter pub get
```

Configure the API base URL in the Flutter API service.

For Android Emulator:

```text
http://10.0.2.2:5000/api
```

For Web:

```text
http://localhost:5000/api
```

### 4️⃣ Run the Application

```bash
flutter run
```

## 🔒 Security Implementation

- Password hashing using bcryptjs.
- JWT-based authentication.
- Protected backend API routes.
- User-specific database queries.
- Environment variables for sensitive backend configuration.
- Password fields excluded from default user queries.

## 📚 Key Learning Outcomes

This project provided practical experience in:

- Developing cross-platform applications with Flutter.
- Building RESTful APIs using Node.js and Express.js.
- Integrating MongoDB with Mongoose.
- Implementing authentication and authorization.
- Managing application state and persistent user sessions.
- Connecting frontend applications with backend services.
- Testing APIs using Thunder Client.
- Deploying full-stack applications.

## 🔮 Future Enhancements

- 📱 Improved desktop and tablet responsiveness.
- 📈 More detailed fitness analytics.
- 🤖 Enhanced AI-powered fitness assistance.
- ⚡ Performance and security improvements.

---

## 👨‍💻 Developer

**Uvaish Shaikh**

*Computer Engineering Student | Aspiring Full-Stack Developer*

\<p>   \<a href="[https://uvaish-dev.netlify.app](https://uvaish-dev.netlify.app)">Portfolio\</a> •   \<a href="[https://linkedin.com/in/uvaish-shaikh](https://linkedin.com/in/uvaish-shaikh)">LinkedIn\</a> •   \<a href="[https://github.com/Shaikh-Uvaish](https://github.com/Shaikh-Uvaish)">GitHub\</a> \</p>

---

\<p align="center">
&#x20; ⭐ If you find this project interesting, consider giving it a star!
\</p>

\<p align="center">
&#x20; \<strong>Built with ❤️ using Flutter, Node.js & MongoDB.\</strong>
\</p>
