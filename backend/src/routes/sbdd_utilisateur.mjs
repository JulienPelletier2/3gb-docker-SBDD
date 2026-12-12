// =====================================================================
// routes/voitures.mjs - GABARIT : verbe HTTP + URL -> controleur
//
// Pour l'activer, une fois voitures_tapi cree dans la base, ajouter
// dans server.js :
//   import voituresRouter from "./routes/voitures.mjs";
//   app.use("/api/voitures", voituresRouter);
//
//   GET    /api/voitures      -> getVoitures()
//   GET    /api/voitures/5    -> getVoitures(5)
//   POST   /api/voitures      -> insertVoiture(body)
//   PUT    /api/voitures/5    -> updateVoiture(5, body)
//   PUT    /api/voitures      -> 400 : id requis
//   DELETE /api/voitures/5    -> deleteVoiture(5)
// =====================================================================

import { Router } from "express";
import * as ctrl from "../controllers/sbdd_utilisateur.mjs";

const router = Router();

router.get("/",       ctrl.lireUtilisateurs);
router.get("/:id",    ctrl.lireUtilisateurs);
router.post("/",      ctrl.creerUtilisateur);
router.put("/:id",    ctrl.modifierUtilisateur);
router.put("/",       ctrl.modifierUtilisateur);
router.delete("/:id", ctrl.supprimerUtilisateur);

export default router;
