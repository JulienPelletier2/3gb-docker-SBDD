CREATE OR REPLACE PACKAGE categorie_tapi AS

    FUNCTION ins_categorie (
        p_id_categorie  catégorie.id_categorie%TYPE DEFAULT NULL,
        p_nom_categorie catégorie.nom%TYPE,
        p_test          VARCHAR2 DEFAULT 'N'
    ) RETURN VARCHAR2;

    FUNCTION upd_categorie (
        p_id_categorie IN catégorie.id_categorie%TYPE,
        p_nom          IN catégorie.nom%TYPE DEFAULT NULL,
        p_test         VARCHAR2 DEFAULT 'N'
    ) RETURN VARCHAR2;

    FUNCTION del_categorie (
        p_id_categorie IN catégorie.id_categorie%TYPE,
        p_test         VARCHAR2 DEFAULT 'N'
    ) RETURN VARCHAR2;

    FUNCTION get_categorie (
        p_id_categorie IN catégorie.id_categorie%TYPE,
        p_debut        IN NUMBER DEFAULT 0,
        p_taille       IN NUMBER DEFAULT 4
    ) RETURN VARCHAR2;

END categorie_tapi;

/
