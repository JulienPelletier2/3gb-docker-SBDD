import { Router } from "express";
import utilisateursRouter from "./sbdd_utilisateur.mjs";
import utilisateursRouter from "./sbdd_produits.mjs";
import utilisateursRouter from "./sbdd_commandes.mjs";


const router = Router();

router.use("/utilisateur", utilisateursRouter);
router.use("/produits", produitsRouter);
router.use("/commandes", commandesRouter);



export default router;