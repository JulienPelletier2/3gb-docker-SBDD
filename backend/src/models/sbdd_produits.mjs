// =====================================================================
// models/sbdd_produits.mjs - acces aux donnees des produits (equipe SBDD)
//
// Copie de models/voitures.mjs adaptee a produits_tapi.
// Ne connait PAS HTTP : ni req, ni res, ni code de statut. Chaque
// fonction appelle sbdd.produits_tapi et retourne le document JSON:API
// qu'elle produit (le code HTTP est choisi par la TAPI).
//
// L'API se connecte avec app3gb : chaque appel est donc qualifie par le
// schema de l'equipe (sbdd.produits_tapi). L'appel PL/SQL est positionnel :
// l'ordre des liaisons suit celui des parametres de la TAPI. Les noms de
// liaison (:categorie_id_categorie) sont en ASCII et correspondent
// exactement aux cles de l'objet de liaisons.
//
// Cles du corps JSON lues ici (en majuscules, comme pour cours) :
//   PRIX, QTE_DISPO, DESCRIPTION, CATEGORIE_ID_CATEGORIE, NOM
// =====================================================================

import { appelerTapi } from "../lib/tapi.mjs";

/**
 * Recupere un produit par son ID, ou la liste des produits si l'ID est absent.
 * La pagination n'est pas transmise : la TAPI utilise ses valeurs par defaut
 * (25 produits), ce qui suffit pour les donnees de depart.
 * @param {number} [idProduit] - undefined pour GET /api/sbdd/produits
 */
export function getProduits(idProduit) {
  return appelerTapi(
    `BEGIN :reto := sbdd.produits_tapi.get_produit(:id_produit); END;`,
    // null : produits_tapi.get_produit retourne alors tous les produits
    { id_produit: idProduit ?? null }
  );
}

/**
 * Insere un nouveau produit.
 * La cle generee n'est pas passee : c'est la base qui l'attribue.
 * @param {Object} produit - { PRIX, QTE_DISPO, DESCRIPTION, CATEGORIE_ID_CATEGORIE, NOM }
 */
export function insertProduit(produit) {
  return appelerTapi(
    `BEGIN
       :reto := sbdd.produits_tapi.ins_produit(:prix, :qte_dispo, :description, :categorie_id_categorie, :nom, :test);
     END;`,
    {
      prix: produit.PRIX ?? null,
      qte_dispo: produit.QTE_DISPO ?? null,
      description: produit.DESCRIPTION ?? null,
      categorie_id_categorie: produit.CATEGORIE_ID_CATEGORIE ?? null,
      nom: produit.NOM ?? null,
      // "N" : la TAPI fait le COMMIT (avec "O", rien n'est valide)
      test: "N",
    },
    { commit: true }
  );
}

/**
 * Met a jour un produit (les attributs absents restent inchanges).
 * @param {number} idProduit - ID du produit a modifier
 * @param {Object} produit   - { PRIX, QTE_DISPO, DESCRIPTION, CATEGORIE_ID_CATEGORIE, NOM }
 */
export function updateProduit(idProduit, produit) {
  return appelerTapi(
    `BEGIN
       :reto := sbdd.produits_tapi.upd_produit(:id_produit, :prix, :qte_dispo, :description, :categorie_id_categorie, :nom, :test);
     END;`,
    {
      id_produit: idProduit,
      // null : la TAPI ne modifie pas la colonne correspondante
      prix: produit.PRIX ?? null,
      qte_dispo: produit.QTE_DISPO ?? null,
      description: produit.DESCRIPTION ?? null,
      categorie_id_categorie: produit.CATEGORIE_ID_CATEGORIE ?? null,
      nom: produit.NOM ?? null,
      test: "N",
    },
    { commit: true }
  );
}

/**
 * Supprime un produit.
 * @param {number} idProduit - ID du produit a supprimer
 */
export function deleteProduit(idProduit) {
  return appelerTapi(
    `BEGIN :reto := sbdd.produits_tapi.del_produit(:id_produit, :test); END;`,
    { id_produit: idProduit, test: "N" },
    { commit: true }
  );
}