CREATE OR REPLACE PACKAGE BODY test_utilisateur_tapi IS

    -- Positifs ---------------------------------------------------

    PROCEDURE ins_utilisateur IS
        l_reponse VARCHAR2(4000);
        l_id      NUMBER;
    BEGIN
        -- Act
        l_reponse := utilisateur_tapi.ins_utilisateur(
            p_nom      => 'Utilisateur test insert',
            p_password => 'motdepasse123',
            p_email    => 'insert.test@exemple.com',
            p_test     => 'O'
        );

        -- Assert
        l_id := JSON_VALUE(l_reponse, '$.data.id' RETURNING NUMBER);
        ut.expect(l_id).to_be_greater_or_equal(1);
    END ins_utilisateur;

    PROCEDURE get_utilisateur IS
        l_reponse VARCHAR2(4000);
        l_id      NUMBER;
    BEGIN
        -- Act : l'usager 1 vient de N11
        l_reponse := utilisateur_tapi.get_utilisateur(p_id_user => 1);

        -- Assert
        l_id := JSON_VALUE(l_reponse, '$.data[0].id' RETURNING NUMBER);
        ut.expect(l_id).to_equal(1);
    END get_utilisateur;

    PROCEDURE upd_utilisateur IS
        l_reponse VARCHAR2(4000);
        l_id      NUMBER;
    BEGIN
        -- Act : l'usager 2 vient de N11
        l_reponse := utilisateur_tapi.upd_utilisateur(
            p_id_user => 2,
            p_nom     => 'Nom modifie',
            p_test    => 'O'
        );

        -- Assert
        l_id := JSON_VALUE(l_reponse, '$.data.id' RETURNING NUMBER);
        ut.expect(l_id).to_equal(2);
    END upd_utilisateur;

    PROCEDURE del_utilisateur IS
        l_reponse_ins VARCHAR2(4000);
        l_reponse     VARCHAR2(4000);
        l_id          NUMBER;
        l_code        NUMBER;
    BEGIN
        -- Arrange : les 3 usagers de N11 sont references par d'autres tables
        -- (suppression = 409). On cree donc un usager jetable, sans commit.
        l_reponse_ins := utilisateur_tapi.ins_utilisateur(
            p_nom      => 'Utilisateur a supprimer',
            p_password => 'motdepasse123',
            p_email    => 'delete.test@exemple.com',
            p_test     => 'O'
        );
        l_id := JSON_VALUE(l_reponse_ins, '$.data.id' RETURNING NUMBER);

        -- Act
        l_reponse := utilisateur_tapi.del_utilisateur(
            p_id_user => l_id,
            p_test    => 'O'
        );

        -- Assert
        l_code := JSON_VALUE(l_reponse, '$.meta.statusCode' RETURNING NUMBER);
        ut.expect(l_code).to_equal(200);
    END del_utilisateur;

    -- Negatifs ---------------------------------------------------

    PROCEDURE ins_utilisateur_null IS
        l_reponse VARCHAR2(4000);
        l_code    NUMBER;
    BEGIN
        -- Act : nom NOT NULL vide
        l_reponse := utilisateur_tapi.ins_utilisateur(
            p_nom      => NULL,
            p_password => 'motdepasse123',
            p_email    => 'null.test@exemple.com',
            p_test     => 'O'
        );

        -- Assert
        l_code := JSON_VALUE(l_reponse, '$.errors[0].status' RETURNING NUMBER);
        ut.expect(l_code).to_equal(400);
    END ins_utilisateur_null;

    PROCEDURE get_utilisateur_inexistant IS
        l_reponse VARCHAR2(4000);
        l_code    NUMBER;
    BEGIN
        l_reponse := utilisateur_tapi.get_utilisateur(p_id_user => -1);

        l_code := JSON_VALUE(l_reponse, '$.errors[0].status' RETURNING NUMBER);
        ut.expect(l_code).to_equal(404);
    END get_utilisateur_inexistant;

    PROCEDURE upd_utilisateur_inexistant IS
        l_reponse VARCHAR2(4000);
        l_code    NUMBER;
    BEGIN
        l_reponse := utilisateur_tapi.upd_utilisateur(
            p_id_user => -1,
            p_nom     => 'Inexistant',
            p_test    => 'O'
        );

        l_code := JSON_VALUE(l_reponse, '$.errors[0].status' RETURNING NUMBER);
        ut.expect(l_code).to_equal(404);
    END upd_utilisateur_inexistant;

    PROCEDURE del_utilisateur_inexistant IS
        l_reponse VARCHAR2(4000);
        l_code    NUMBER;
    BEGIN
        l_reponse := utilisateur_tapi.del_utilisateur(
            p_id_user => -1,
            p_test    => 'O'
        );

        l_code := JSON_VALUE(l_reponse, '$.errors[0].status' RETURNING NUMBER);
        ut.expect(l_code).to_equal(404);
    END del_utilisateur_inexistant;

    -- Nettoyage apres chaque test (rollback(manual) : rien n'est annule seul)
    PROCEDURE rollback_after_test IS
    BEGIN
        ROLLBACK;
    END rollback_after_test;

END test_utilisateur_tapi;
/
SHOW ERRORS;

EXIT;