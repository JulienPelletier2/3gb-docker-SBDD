// =====================================================================
// models/sbdd_categories.mjs - acces aux donnees des categories (SBDD)
//
// Ce fichier suppose la table CATEGORIE et le paquetage categorie_tapi
// dans le schema sbdd. Le paquetage suit le meme contrat que cours_tapi
// (chaque fonction retourne un VARCHAR2 au format JSON:API).
//
// L'API se connecte avec app3gb : chaque appel est qualifie par le
// schema de l'equipe (sbdd.categorie_tapi...).
// Les noms de liaison (:nom_categorie) sont libres : l'appel est positionnel.
//
// Comme models/cours.mjs, ce fichier ne connait PAS HTTP.
// =====================================================================

import { appelerTapi } from "../lib/tapi.mjs";

/**
 * Recupere une categorie par son ID, ou toutes les categories si l'ID est absent.
 * @param {number} [idCategorie] - undefined pour GET /api/sbdd/categories
 */
export function getCategories(idCategorie) {
  return appelerTapi(
    `BEGIN :reto := sbdd.categorie_tapi.get_categorie(:id_categorie); END;`,
    { id_categorie: idCategorie ?? null }
  );
}

/**
 * Insere une nouvelle categorie.
 * L'id est genere par la base : la TAPI recoit NULL pour p_id_categorie.
 * @param {Object} categorie - { NOM_CATEGORIE }
 */
export function insertCategorie(categorie) {
  return appelerTapi(
    `BEGIN
       :reto := sbdd.categorie_tapi.ins_categorie(NULL, :nom_categorie, :test);
     END;`,
    {
      nom_categorie: categorie.NOM_CATEGORIE,
      test: "N",
    },
    { commit: true }
  );
}

/**
 * Met a jour une categorie.
 * @param {number} idCategorie - ID de la categorie a modifier
 * @param {Object} categorie   - { NOM_CATEGORIE }
 */
export function updateCategorie(idCategorie, categorie) {
  return appelerTapi(
    `BEGIN
       :reto := sbdd.categorie_tapi.upd_categorie(:id_categorie, :nom_categorie, :test);
     END;`,
    {
      id_categorie: idCategorie,
      nom_categorie: categorie.NOM_CATEGORIE,
      test: "N",
    },
    { commit: true }
  );
}

/**
 * Supprime une categorie.
 * @param {number} idCategorie - ID de la categorie a supprimer
 */
export function deleteCategorie(idCategorie) {
  return appelerTapi(
    `BEGIN :reto := sbdd.categorie_tapi.del_categorie(:id_categorie, :test); END;`,
    { id_categorie: idCategorie, test: "N" },
    { commit: true }
  );
}
