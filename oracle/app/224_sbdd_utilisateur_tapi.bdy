CREATE OR REPLACE PACKAGE BODY utilisateur_tapi AS

    gc_scope_prefix CONSTANT VARCHAR2(261) := lower($$plsql_unit_owner || '.' || $$plsql_unit) || '.';
FUNCTION err_json (
        p_status IN VARCHAR2,
        p_title  IN VARCHAR2,
        p_detail IN VARCHAR2,
        p_code   IN NUMBER
    ) RETURN VARCHAR2 IS
    BEGIN
        RETURN JSON_OBJECT(
            'errors' VALUE JSON_ARRAY(
                JSON_OBJECT(
                    'status' VALUE p_status,
                    'title'  VALUE p_title,
                    'detail' VALUE p_detail,
                    'code'   VALUE TO_CHAR(p_code),
                    'meta'   VALUE JSON_OBJECT(
                        'timestamp' VALUE TO_CHAR(SYSDATE, 'YYYY-MM-DD"T"HH24:MI:SS')
                    )
                )
            )
        );
    END err_json;
/**

    * Description fonction pour retourner les information d'un utilisateur 
    *
    * @version      2.1.0           refonte pour traiter les exceptions en tableau JSON et ajout de status, et format JSON:API
    *
    * @example      l_resultat := utilisateur_tapi.get_utilisateur (12);
    *
    * @issue        n/a
    * @author       Samuel Geoffroy
    * @created      2026-11-15
    * @param        p_id_user           la clé primaire de l'utilisateur à retourner les informations, si null retourne tous les utilutilisateur.
    * @return       l_reponse           tableau JSON qui contient les informations des utilisateurs
    * @exception    ex_aucun_user      si aucun utilisateur ne correspond aux critères une exception Oracle est levée avec un code d erreur -20001
    * @exception    OTHERS              excepttion autre non traitée, retourné dans un objet JSON avec status et code d erreur -999
    */
    FUNCTION get_utilisateur (
        p_id_user IN utilisateur.id_user%TYPE DEFAULT NULL,
        p_limite  IN NUMBER DEFAULT 25,
        p_debut   IN NUMBER DEFAULT 0,
        p_taille  IN NUMBER DEFAULT 25
    ) RETURN VARCHAR2 IS
        l_scope          logger_logs.scope%TYPE := gc_scope_prefix || 'get_utilisateur';
        l_params         logger.tab_param;
        l_json_users     CLOB;
        l_reponse_clob   CLOB;
        l_reponse        VARCHAR2(32767);
        ex_aucun_user    EXCEPTION;
    BEGIN
        logger.append_param(l_params, 'p_id_user', p_id_user);
        logger.append_param(l_params, 'p_limite', p_limite);
        logger.append_param(l_params, 'p_debut', p_debut);
        logger.append_param(l_params, 'p_taille', p_taille);
        logger.log('>>>DÉBUT de la sélection', l_scope, NULL, l_params);

        SELECT JSON_ARRAYAGG(
                   JSON_OBJECT(
                       'type'       VALUE 'utilisateur',
                       'id'         VALUE id_user,
                       'attributes' VALUE JSON_OBJECT(
                           'nom'   VALUE nom,
                           'email' VALUE email
                       )
                   )
                   ORDER BY id_user
                   RETURNING CLOB
               )
          INTO l_json_users
          FROM (
              SELECT id_user, nom, email
                FROM utilisateur
               WHERE id_user = coalesce(p_id_user, id_user)
               ORDER BY id_user
              OFFSET p_debut ROWS FETCH NEXT
                  CASE WHEN p_limite > 0 THEN LEAST(p_limite, p_taille) ELSE p_taille END
              ROWS ONLY
          );

        IF l_json_users IS NULL THEN
            RAISE ex_aucun_user;
        END IF;

        SELECT JSON_OBJECT(
                   'data' VALUE l_json_users FORMAT JSON,
                   'meta' VALUE JSON_OBJECT(
                       'status'     VALUE 'success',
                       'statusCode' VALUE 200,
                       'pagination' VALUE JSON_OBJECT(
                           'offset' VALUE p_debut,
                           'limit'  VALUE CASE WHEN p_limite > 0 THEN LEAST(p_limite, p_taille) ELSE p_taille END
                       )
                   )
                   RETURNING CLOB
               )
          INTO l_reponse_clob
          FROM dual;

        l_reponse := DBMS_LOB.SUBSTR(l_reponse_clob, 32767, 1);

        logger.log('>>>FIN de la sélection', l_scope, NULL, l_params);
        RETURN l_reponse;

    EXCEPTION
        WHEN ex_aucun_user THEN
            logger.log_error('>>>ERREUR de type ex_aucun_user', l_scope, NULL, l_params);
            RETURN err_json('404', 'Utilisateur non trouvé',
                            'Aucun utilisateur trouvé pour cette recherche', -20001);
        WHEN OTHERS THEN
            ROLLBACK;
            logger.log_error('>>>ERREUR de type OTHERS', l_scope, NULL, l_params);
            RETURN err_json('500', 'Erreur système',
                            'Erreur OTHERS lors de la sélection de l''utilisateur', SQLCODE);
    END get_utilisateur;

/** Description fonction pour effacer un utilisateur
    *
    * @version      2.1.0               refonte pour traiter les exceptions en tableau JSON et ajout de status et format JSON:API
    *
    * @example     l_resultat := utilisateur_tapi.del_utilisateur (12);
    *
    * @issue: n/a
    *
    * @author       Samuel Geoffroy 
    * @created      2026-11-15
    * @param        p_id_user            la clé primaire de l'utlisateur  à supprimer
    * @return       l_reponse           objet JSON avec un status et la clé primaire id_user créée
    * @exception    ex_id_is_null       si le paramètre p_id_user est null, retourne dans un objet JSON avec status et code d erreur -1
    * @exception    ex_id_inexistant    si aucune rangée dans la table ne correspond au p_id_user, code d erreur -2
    * @exception    OTHERS              excepttion autre non traitée, retourné dans un objet JSON avec status et code d erreur -999
    */

    FUNCTION del_utilisateur (
        p_id_user IN utilisateur.id_user%TYPE,
        p_test    IN VARCHAR2 DEFAULT 'N'
    ) RETURN VARCHAR2 IS
        l_scope            logger_logs.scope%TYPE := gc_scope_prefix || 'del_utilisateur';
        l_params           logger.tab_param;
        l_nbre_rangee      NUMBER;
        l_reponse          VARCHAR2(4000);
        l_error_code       NUMBER;
        ex_id_is_null      EXCEPTION;
        ex_id_inexistant   EXCEPTION;
        ex_user_lie        EXCEPTION;
        PRAGMA EXCEPTION_INIT(ex_user_lie, -2292);
    BEGIN
        logger.append_param(l_params, 'p_id_user', p_id_user);
        logger.append_param(l_params, 'p_test', p_test);
        logger.log('>>>DÉBUT de la suppression', l_scope, NULL, l_params);

        IF p_id_user IS NULL THEN
            RAISE ex_id_is_null;
        END IF;

        DELETE FROM utilisateur
         WHERE id_user = p_id_user;

        l_nbre_rangee := SQL%ROWCOUNT;
        logger.append_param(l_params, 'SQL%ROWCOUNT', l_nbre_rangee);

        IF l_nbre_rangee = 0 THEN
            RAISE ex_id_inexistant;
        END IF;

        IF p_test = 'N' THEN
            COMMIT;
        END IF;

        l_reponse := JSON_OBJECT(
            'data' VALUE JSON_OBJECT(
                'type' VALUE 'utilisateur',
                'id'   VALUE p_id_user
            ),
            'meta' VALUE JSON_OBJECT(
                'status'     VALUE 'success',
                'statusCode' VALUE 200
            )
        );

        logger.log('>>>FIN de la suppression', l_scope, NULL, l_params);
        RETURN l_reponse;

    EXCEPTION
        WHEN ex_id_is_null THEN
            ROLLBACK;
            logger.log_error('>>>ERREUR de type ex_id_is_null', l_scope, NULL, l_params);
            RETURN err_json('400', 'ID de l''utilisateur requis',
                            'L''id est null lors de la suppression de l''utilisateur', -1);
        WHEN ex_id_inexistant THEN
            ROLLBACK;
            logger.log_error('>>>ERREUR de type ex_id_inexistant', l_scope, NULL, l_params);
            RETURN err_json('404', 'Utilisateur non trouvé',
                            'Aucun utilisateur avec l''id ' || p_id_user, -2);
        WHEN ex_user_lie THEN
            l_error_code := SQLCODE;
            ROLLBACK;
            logger.log_error('>>>ERREUR de type ex_user_lie', l_scope, NULL, l_params);
            RETURN err_json('409', 'Conflit : utilisateur lié à d''autres données',
                            'Impossible de supprimer l''utilisateur ' || p_id_user
                            || ' : il est référencé par des rôles, sessions, commandes ou gâteaux',
                            l_error_code);
        WHEN OTHERS THEN
            l_error_code := SQLCODE;
            ROLLBACK;
            logger.log_error('>>>ERREUR de type OTHERS', l_scope, NULL, l_params);
            RETURN err_json('500', 'Erreur système',
                            'Erreur OTHERS lors de la suppression de l''utilisateur', l_error_code);
    END del_utilisateur;

     /*Description   fonction pour mettre à jour un utilisateur - ATTENTION cette fonction ne peut pas mettre une colonne à null
    *
    * @version      2.1.0               refonte pour traiter les exceptions en tableau JSON et ajout de status et format JSON:API
    *
    * @example      l_resultat : = utilisateur_tapi.upd_utilisateur (12,Jean-Michel);
    *
    * @issue        problème xyz
    *
    * @author       Samuel Geoffroy 
    * @created      2026-11-15
    * @param        p_id_user           la clé primaire de l'utilisateur qu'on veut update   
    * @param        p_nom               le nom de l'utilisateur 
    * @param        p_email             l'email de l'utilisateur
    * @param        p_password          le mot de passe de l'utilisateur
    * @return       l_reponse           objet JSON avec un status et la clé primaire id_utilisateur de lutilisateur créée
    * @exception    ex_id_is_null       si le paramètre p_id_user est null, retourne dans un objet JSON avec status et code d erreur -1
    * @exception    OTHERS              excepttion autre non traitée, retourné dans un objet JSON avec status et code d erreur -999
    */
    FUNCTION upd_utilisateur (
        p_id_user  IN utilisateur.id_user%TYPE,
        p_nom      IN utilisateur.nom%TYPE DEFAULT NULL,
        p_password IN utilisateur.motdepasse%TYPE DEFAULT NULL,
        p_email    IN utilisateur.email%TYPE DEFAULT NULL,
        p_test     IN VARCHAR2 DEFAULT 'N'
    ) RETURN VARCHAR2 IS
        l_scope          logger_logs.scope%TYPE := gc_scope_prefix || 'upd_utilisateur';
        l_params         logger.tab_param;
        rec_utilisateur  utilisateur%ROWTYPE;
        l_reponse        VARCHAR2(4000);
        l_error_code     NUMBER;
        ex_id_is_null    EXCEPTION;
    BEGIN
        logger.append_param(l_params, 'p_id_user', p_id_user);
        logger.append_param(l_params, 'p_nom', p_nom);
        logger.append_param(l_params, 'p_email', p_email);
        logger.append_param(l_params, 'p_test', p_test);
        logger.log('>>>DÉBUT de la mise à jour', l_scope, NULL, l_params);

        IF p_id_user IS NULL THEN
            RAISE ex_id_is_null;
        END IF;

        -- lève NO_DATA_FOUND (code 100) si l'id n'existe pas
        SELECT id_user, nom, email, motdepasse
          INTO rec_utilisateur
          FROM utilisateur
         WHERE id_user = p_id_user;

        UPDATE utilisateur
           SET nom        = coalesce(p_nom, rec_utilisateur.nom),
               email      = coalesce(p_email, rec_utilisateur.email),
               motdepasse = coalesce(p_password, rec_utilisateur.motdepasse)
         WHERE id_user = p_id_user
        RETURNING id_user, nom, email, motdepasse INTO rec_utilisateur;

        IF p_test = 'N' THEN
            COMMIT;
        END IF;

        l_reponse := JSON_OBJECT(
            'data' VALUE JSON_OBJECT(
                'type'       VALUE 'utilisateur',
                'id'         VALUE p_id_user,
                'attributes' VALUE JSON_OBJECT(
                    'nom'   VALUE rec_utilisateur.nom,
                    'email' VALUE rec_utilisateur.email
                )
            ),
            'meta' VALUE JSON_OBJECT(
                'status'     VALUE 'success',
                'statusCode' VALUE 200
            )
        );

        logger.log('>>>FIN de la mise à jour', l_scope, NULL, l_params);
        RETURN l_reponse;

    EXCEPTION
        WHEN ex_id_is_null THEN
            ROLLBACK;
            logger.log_error('>>>ERREUR de type ex_id_is_null', l_scope, NULL, l_params);
            RETURN err_json('400', 'ID de l''utilisateur requis',
                            'L''id est null lors de la mise à jour de l''utilisateur', -1);
        WHEN NO_DATA_FOUND THEN
            l_error_code := SQLCODE;
            ROLLBACK;
            logger.log_error('>>>ERREUR de type ex_id_inexistant', l_scope, NULL, l_params);
            RETURN err_json('404', 'Utilisateur non trouvé',
                            'Aucun utilisateur avec l''id ' || p_id_user, l_error_code);
        WHEN DUP_VAL_ON_INDEX THEN
            l_error_code := SQLCODE;
            ROLLBACK;
            logger.log_error('>>>ERREUR de type DUP_VAL_ON_INDEX', l_scope, NULL, l_params);
            RETURN err_json('409', 'Doublon',
                            'Un utilisateur avec ce courriel existe déjà', l_error_code);
        WHEN OTHERS THEN
            l_error_code := SQLCODE;
            ROLLBACK;
            logger.log_error('>>>ERREUR de type OTHERS', l_scope, NULL, l_params);
            RETURN err_json('500', 'Erreur système',
                            'Erreur OTHERS lors de la mise à jour de l''utilisateur', l_error_code);
    END upd_utilisateur;

    /**
    * Description   fonction pour insérer un utilisateur
    *
    * @version      2.1.0               refonte pour traiter les exceptions en tableau JSON et ajout de status et format JSON:API
    *
    * @example      l_resultant := utlisateur_tapi.ins_utlisateur ('Jean-Michel LaRoche', 'email@gmail.com', 'motDePasse1234');
    *
    * @issue        problème xyz
    *
    * @author       Samuel Geoffroy
    * @created      2026-11-15
    * @param        p_nom               Nom et Prénom du nouvel utilisateur
    * @param        p_email             l'email de l'utilisateur NULL par défault 
    * @param        p_password          le mot de passe de l'utilisateur
    * @param        p_test              paramètre pour ne pas sauvegarder les tests, si 'N' alors commit 'N' par Default
    * @return       l_reponse           objet JSON avec un status et la clé primaire id_user de l'utilisateur créée
    * @exception    ex_params_obli_null  si le nom ou le mot de passe est null, retourné dans un objet JSON avec status et code d erreur -1400
    * @exception    OTHERS              excepttion autre non traitée, retourné dans un objet JSON avec status et code d erreur -999
    */
    FUNCTION ins_utilisateur (
        p_nom      IN utilisateur.nom%TYPE,
        p_password IN utilisateur.motdepasse%TYPE,
        p_email    IN utilisateur.email%TYPE DEFAULT NULL,
        p_test     IN VARCHAR2 DEFAULT 'N'
    ) RETURN VARCHAR2 IS
        l_scope             logger_logs.scope%TYPE := gc_scope_prefix || 'ins_utilisateur';
        l_params            logger.tab_param;
        l_id_user           utilisateur.id_user%TYPE;
        l_reponse           VARCHAR2(4000);
        l_error_code        NUMBER;
        ex_params_obli_null EXCEPTION;
        PRAGMA EXCEPTION_INIT(ex_params_obli_null, -1400);
    BEGIN
        logger.append_param(l_params, 'p_nom', p_nom);
        logger.append_param(l_params, 'p_email', p_email);
        logger.append_param(l_params, 'p_test', p_test);
        logger.log('>>>DÉBUT de l''insertion', l_scope, NULL, l_params);

        INSERT INTO utilisateur (nom, motdepasse, email)
        VALUES (p_nom, p_password, p_email)
        RETURNING id_user INTO l_id_user;

        logger.append_param(l_params, 'l_id_user', l_id_user);

        IF p_test = 'N' THEN
            COMMIT;
        END IF;

        l_reponse := JSON_OBJECT(
            'data' VALUE JSON_OBJECT(
                'type'       VALUE 'utilisateur',
                'id'         VALUE l_id_user,
                'attributes' VALUE JSON_OBJECT(
                    'nom'   VALUE p_nom,
                    'email' VALUE p_email
                )
            ),
            'meta' VALUE JSON_OBJECT(
                'status'     VALUE 'success',
                'statusCode' VALUE 201
            )
        );

        logger.log('>>>FIN de l''insertion', l_scope, NULL, l_params);
        RETURN l_reponse;

    EXCEPTION
        WHEN ex_params_obli_null THEN
            l_error_code := SQLCODE;
            ROLLBACK;
            logger.log_error('>>>ERREUR de type ex_params_obli_null', l_scope, NULL, l_params);
            RETURN err_json('400', 'Nom ou mot de passe requis',
                            'Colonne obligatoire NULL lors de l''insertion ORA-01400', l_error_code);
        WHEN DUP_VAL_ON_INDEX THEN
            l_error_code := SQLCODE;
            ROLLBACK;
            logger.log_error('>>>ERREUR de type DUP_VAL_ON_INDEX', l_scope, NULL, l_params);
            RETURN err_json('409', 'Doublon',
                            'Un utilisateur avec ce courriel existe déjà', l_error_code);
        WHEN OTHERS THEN
            l_error_code := SQLCODE;
            ROLLBACK;
            logger.log_error('>>>ERREUR de type OTHERS', l_scope, NULL, l_params);
            RETURN err_json('500', 'Erreur système',
                            'Erreur OTHERS lors de l''insertion de l''utilisateur', l_error_code);
    END ins_utilisateur;

END utilisateur_tapi;
/
SHOW ERRORS;

EXIT;