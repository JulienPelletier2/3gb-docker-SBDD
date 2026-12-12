CREATE OR REPLACE PACKAGE utilisateur_tapi AS

    FUNCTION get_utilisateur (
        p_id_user IN utilisateur.id_user%TYPE DEFAULT NULL,
        p_limite  IN NUMBER DEFAULT 25,
        p_debut   IN NUMBER DEFAULT 0,
        p_taille  IN NUMBER DEFAULT 25
    ) RETURN VARCHAR2;

    FUNCTION ins_utilisateur (
        p_nom      IN utilisateur.nom%TYPE,
        p_password IN utilisateur.motdepasse%TYPE,
        p_email    IN utilisateur.email%TYPE DEFAULT NULL,
        p_test     IN VARCHAR2 DEFAULT 'N'
    ) RETURN VARCHAR2;

    FUNCTION upd_utilisateur (
        p_id_user  IN utilisateur.id_user%TYPE,
        p_nom      IN utilisateur.nom%TYPE DEFAULT NULL,
        p_password IN utilisateur.motdepasse%TYPE DEFAULT NULL,
        p_email    IN utilisateur.email%TYPE DEFAULT NULL,
        p_test     IN VARCHAR2 DEFAULT 'N'
    ) RETURN VARCHAR2;

    FUNCTION del_utilisateur (
        p_id_user IN utilisateur.id_user%TYPE,
        p_test    IN VARCHAR2 DEFAULT 'N'
    ) RETURN VARCHAR2;

END utilisateur_tapi;
/
SHOW ERRORS;

EXIT;