// =====================================================================
// controllers/sbdd_categories.mjs - lit req, valide, choisit le code HTTP
//
// Aucun SQL ici : il reste dans models/sbdd_categories.mjs.
// Pas de try/catch : Express 5 envoie une promesse rejetee (ou une
// ErreurApi lancee) au middleware d'erreur de server.js.
// =====================================================================

import logger from "../lib/logger.mjs";
import { ErreurApi } from "../lib/erreurs.mjs";
import {
  getCategories,
  insertCategorie,
  updateCategorie,
  deleteCategorie,
} from "../models/sbdd_categories.mjs";

// Le code HTTP vient du document JSON:API retourne par categorie_tapi :
// meta.statusCode en cas de succes, errors[0].status sinon.
function codeHttp(doc) {
  if (doc?.meta?.statusCode)
    return Number(doc.meta.statusCode);
  if (doc?.errors?.[0]?.status)
    return Number(doc.errors[0].status);
  return 200;
}

function repondre(res, doc, codeSucces) {
  const code = doc.errors ? codeHttp(doc) : (codeSucces ?? codeHttp(doc));
  logger.log("info", `Code HTTP envoyé: ${code}`);
  res.status(code).json(doc);
}

// /api/sbdd/categories/abc : 400 plutot qu'une erreur Oracle (ORA-06502 -> 500)
function idValide(id) {
  if (!/^\d+$/.test(id ?? "")) {
    throw new ErreurApi(400, "Paramètres invalides",
      "L'id de la catégorie doit être un entier positif.", "-1");
  }
  return Number(id);
}

function corpsValide(body) {
  if (!body || typeof body !== "object" || Array.isArray(body)) {
    throw new ErreurApi(400, "Paramètre catégorie invalide",
      "Le corps de la requête doit être un objet JSON.", "-1");
  }
  return body;
}

// GET /api/sbdd/categories et GET /api/sbdd/categories/:id
// req.params.id est undefined sur /api/sbdd/categories : getCategories() renvoie la liste.
export async function lireCategories(req, res) {
  const id = req.params.id === undefined ? undefined : idValide(req.params.id);
  repondre(res, await getCategories(id));
}

// POST /api/sbdd/categories : req.body est deja converti par express.json()
export async function creerCategorie(req, res) {
  repondre(res, await insertCategorie(corpsValide(req.body)), 201);
}

// PUT /api/sbdd/categories/:id (et PUT /api/sbdd/categories, sans id : 400)
export async function modifierCategorie(req, res) {
  const id = idValide(req.params.id);
  repondre(res, await updateCategorie(id, corpsValide(req.body)));
}

// DELETE /api/sbdd/categories/:id
export async function supprimerCategorie(req, res) {
  repondre(res, await deleteCategorie(idValide(req.params.id)));
}
