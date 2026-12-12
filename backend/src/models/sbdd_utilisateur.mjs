// =====================================================================
// models/sbdd_utilisateurs.mjs - acces aux donnees des utilisateurs
// TAPI : sbdd.utilisateur_tapi (schema de l'equipe)
// Ce fichier ne connait PAS HTTP.
// =====================================================================

import { appelerTapi } from "../lib/tapi.mjs";

/**
 * Recupere un utilisateur par son ID, ou tous les utilisateurs si l'ID est absent.
 * @param {number} [idUtilisateur] - undefined pour GET /api/utilisateurs
 */
export function getUtilisateurs(idUtilisateur) {
  return appelerTapi(
    `BEGIN :reto := sbdd.utilisateur_tapi.get_utilisateur(:id_utilisateur); END;`,
    { id_utilisateur: idUtilisateur ?? null }
  );
}

/**
 * Insere un nouvel utilisateur.
 * @param {Object} utilisateur - { NOM, EMAIL, MOTDEPASSE }
 */
export function insertUtilisateur(utilisateur) {
  return appelerTapi(
    `BEGIN
       :reto := sbdd.utilisateur_tapi.ins_utilisateur(:nom, :motdepasse, :email, :test);
     END;`,
    {
      nom: utilisateur.NOM,
      motdepasse: utilisateur.MOTDEPASSE,
      email: utilisateur.EMAIL,
      test: "N",
    },
    { commit: true }
  );
}

/**
 * Met a jour un utilisateur.
 * @param {number} idUtilisateur - ID de l'utilisateur a modifier
 * @param {Object} utilisateur   - { NOM, EMAIL, MOTDEPASSE }
 */
export function updateUtilisateur(idUtilisateur, utilisateur) {
  return appelerTapi(
    `BEGIN
       :reto := sbdd.utilisateur_tapi.upd_utilisateur(:id_utilisateur, :nom, :motdepasse, :email, :test);
     END;`,
    {
      id_utilisateur: idUtilisateur,
      nom: utilisateur.NOM,
      motdepasse: utilisateur.MOTDEPASSE,
      email: utilisateur.EMAIL,
      test: "N",
    },
    { commit: true }
  );
}

/**
 * Supprime un utilisateur.
 * @param {number} idUtilisateur - ID de l'utilisateur a supprimer
 */
export function deleteUtilisateur(idUtilisateur) {
  return appelerTapi(
    `BEGIN :reto := sbdd.utilisateur_tapi.del_utilisateur(:id_utilisateur, :test); END;`,
    { id_utilisateur: idUtilisateur, test: "N" },
    { commit: true }
  );
}