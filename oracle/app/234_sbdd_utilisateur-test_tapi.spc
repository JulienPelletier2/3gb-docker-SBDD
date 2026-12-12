CREATE OR REPLACE PACKAGE test_utilisateur_tapi IS

    --%suite(Tests de utilisateur_tapi)
    --%suitepath(alltests)
    --%rollback(manual)

    --%test(ins_utilisateur : insertion valide retourne un id >= 1)
    PROCEDURE ins_utilisateur;

    --%test(get_utilisateur : id existant des donnees de depart)
    PROCEDURE get_utilisateur;

    --%test(upd_utilisateur : id existant)
    PROCEDURE upd_utilisateur;

    --%test(del_utilisateur : id existant, statusCode 200)
    PROCEDURE del_utilisateur;

    --%test(ins_utilisateur_null : nom vide donne 400)
    PROCEDURE ins_utilisateur_null;

    --%test(get_utilisateur_inexistant : id -1 donne 404)
    PROCEDURE get_utilisateur_inexistant;

    --%test(upd_utilisateur_inexistant : id -1 donne 404)
    PROCEDURE upd_utilisateur_inexistant;

    --%test(del_utilisateur_inexistant : id -1 donne 404)
    PROCEDURE del_utilisateur_inexistant;

    --%aftereach
    PROCEDURE rollback_after_test;

END test_utilisateur_tapi;
/
SHOW ERRORS;

EXIT;