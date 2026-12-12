import { Router } from "express";
import utilisateursRouter from "./sbdd_utilisateur.mjs";

const router = Router();

router.use("/utilisateur", utilisateursRouter);

export default router;