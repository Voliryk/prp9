// server.js — to-do API з автентифікацією JWT (Express + Mongoose)
require("dotenv").config({ quiet: true });
const express = require("express");
const cors = require("cors");
const mongoose = require("mongoose");

const authRoutes = require("./routes/auth");
const taskRoutes = require("./routes/tasks");
const auth = require("./middleware/auth");

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

// Відкриті маршрути: реєстрація та логін
app.use("/api/auth", authRoutes);

// Захищені маршрути: усі /api/tasks проходять через middleware auth
app.use("/api/tasks", auth, taskRoutes);

mongoose
    .connect(process.env.DB_URI)
    .then(() => {
        console.log("✅ Підключено до MongoDB");
        app.listen(PORT, () => console.log(`🚀 Сервер: http://localhost:${PORT}`));
    })
    .catch(err => {
        console.error("❌ Помилка підключення:", err.message);
        process.exit(1);
    });
