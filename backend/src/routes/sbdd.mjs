import { Router } from "express";

import utilisateursRouter from "./sbdd_utilisateur.mjs";
import produitsRouter from "./sbdd_produits.mjs";
import commandesRouter from "./sbdd_commandes.mjs";

const router = Router();

router.use("/utilisateur", utilisateursRouter);
router.use("/produits", produitsRouter);
router.use("/commandes", commandesRouter);

export default router;