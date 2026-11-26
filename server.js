
import express from "express";
import cors from "cors";
import dotenv from "dotenv";

import db from "./config/db.js";
import childRoutes from "./routes/childRoutes.js";

dotenv.config();

const app = express();

app.use(cors());
app.use(express.json());

app.get("/", (req, res) => {
    res.send("LittleSteps Daycare Backend is running");
});

app.use("/api/children", childRoutes);

const PORT = process.env.PORT || 5000;

app.listen(PORT, async () => {
    try {
        const connection = await db.getConnection();

        console.log("MySQL connected successfully");

        connection.release();

    } catch (error) {
        console.log("Database connection failed:", error.message);
    }

    console.log("Server running on port:",PORT);
});
