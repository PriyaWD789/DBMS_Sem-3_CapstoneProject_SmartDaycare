
import express from "express";

import {
    getChildren,
    getChildById,
    addChild,
    updateChild,
    deleteChild
} from "../controllers/childController.js";

const router = express.Router();

router.get("/", getChildren);
router.get("/:id", getChildById);
router.post("/", addChild);
router.put("/:id", updateChild);
router.delete("/:id", deleteChild);

export default router;
