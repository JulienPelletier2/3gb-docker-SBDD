// =====================================================================
// routes/sbdd_commandes.mjs - verbe HTTP + URL -> controleur
//
// Monte par routes/sbdd.mjs sous /api/sbdd/commandes :
//   GET    /api/sbdd/commandes      -> lireCommandes()
//   GET    /api/sbdd/commandes/5    -> lireCommandes(5)
//   POST   /api/sbdd/commandes      -> creerCommande(body)
//   PUT    /api/sbdd/commandes/5    -> modifierCommande(5, body)
//   PUT    /api/sbdd/commandes      -> 400 : id requis
//   DELETE /api/sbdd/commandes/5    -> supprimerCommande(5)
// =====================================================================

import { Router } from "express";
import * as ctrl from "../controllers/sbdd_commandes.mjs";

const router = Router();

router.get("/",       ctrl.lireCommandes);
router.get("/:id",    ctrl.lireCommandes);
router.post("/",      ctrl.creerCommande);
router.put("/:id",    ctrl.modifierCommande);
router.put("/",       ctrl.modifierCommande);
router.delete("/:id", ctrl.supprimerCommande);

export default router;
