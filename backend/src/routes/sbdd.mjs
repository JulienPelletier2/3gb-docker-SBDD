import { Router } from "express";
import commandesRouter from "./sbdd_commandes.mjs";
import produitsRouter from "./sbdd_produits.mjs";

const router = Router();

router.use("/commandes", commandesRouter);   // -> /api/sbdd/commandes
router.use("/produits", produitsRouter);     // -> /api/sbdd/produits

export default router;