
import db from "../config/db.js";
import { randomUUID } from "crypto";

// Get all children
export const getChildren = async (req, res) => {
    try {
        const [children] = await db.execute(
            "SELECT * FROM Child ORDER BY created_at DESC"
        );

        res.status(200).json(children);

    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

// Get child by ID
export const getChildById = async (req, res) => {
    try {
        const [children] = await db.execute(
            "SELECT * FROM Child WHERE id = ?",
            [req.params.id]
        );

        if (children.length === 0) {
            return res.status(404).json({ message: "Child not found" });
        }

        res.status(200).json(children[0]);

    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

// Add a new child
export const addChild = async (req, res) => {
    try {
        const { first_name, last_name, date_of_birth, gender, notes } = req.body;

        if (!first_name || !last_name || !date_of_birth || !gender) {
            return res.status(400).json({
                message: "Required fields are missing"
            });
        }

        const id = randomUUID();

        await db.execute(
            `INSERT INTO Child
            (id, first_name, last_name, date_of_birth, gender, notes)
            VALUES (?, ?, ?, ?, ?, ?)`,
            [id, first_name, last_name, date_of_birth, gender, notes || null]
        );

        res.status(201).json({
            message: "Child added successfully",
            id: id
        });

    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

// Update child details
export const updateChild = async (req, res) => {
    try {
        const { first_name, last_name, date_of_birth, gender, notes } = req.body;

        if (!first_name || !last_name || !date_of_birth || !gender) {
            return res.status(400).json({
                message: "Required fields are missing"
            });
        }

        const [result] = await db.execute(
            `UPDATE Child
            SET first_name = ?, last_name = ?, date_of_birth = ?,
                gender = ?, notes = ?
            WHERE id = ?`,
            [first_name, last_name, date_of_birth, gender, notes || null, req.params.id]
        );

        if (result.affectedRows === 0) {
            return res.status(404).json({ message: "Child not found" });
        }

        res.status(200).json({
            message: "Child updated successfully"
        });

    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};

// Delete child
export const deleteChild = async (req, res) => {
    try {
        const [result] = await db.execute(
            "DELETE FROM Child WHERE id = ?",
            [req.params.id]
        );

        if (result.affectedRows === 0) {
            return res.status(404).json({ message: "Child not found" });
        }

        res.status(200).json({
            message: "Child deleted successfully"
        });

    } catch (error) {
        res.status(500).json({ message: error.message });
    }
};
