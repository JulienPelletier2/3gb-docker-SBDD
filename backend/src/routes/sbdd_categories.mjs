// =====================================================================
// routes/sbdd_categories.mjs - verbe HTTP + URL -> controleur
//
// Branche dans routes/sbdd.mjs (routeur de l'equipe, monte sous /api/sbdd) :
//   import categoriesRouter from "./sbdd_categories.mjs";
//   router.use("/categories", categoriesRouter);
//
//   GET    /api/sbdd/categories      -> getCategories()
//   GET    /api/sbdd/categories/5    -> getCategories(5)
//   POST   /api/sbdd/categories      -> insertCategorie(body)
//   PUT    /api/sbdd/categories/5    -> updateCategorie(5, body)
//   PUT    /api/sbdd/categories      -> 400 : id requis
//   DELETE /api/sbdd/categories/5    -> deleteCategorie(5)
// =====================================================================

import { Router } from "express";
import * as ctrl from "../controllers/sbdd_categories.mjs";

const router = Router();

router.get("/",       ctrl.lireCategories);
router.get("/:id",    ctrl.lireCategories);
router.post("/",      ctrl.creerCategorie);
router.put("/:id",    ctrl.modifierCategorie);
router.put("/",       ctrl.modifierCategorie);
router.delete("/:id", ctrl.supprimerCategorie);

export default router;
