CREATE OR REPLACE PACKAGE test_categorie_tapi AS
    --%suite(Tests unitaires pour le package Categorie TAPI)
    --%suitepath(alltests)
    --%rollback(manual)

    --%aftereach
    PROCEDURE after_each;

    --%test(Tester l insertion d une categorie avec succes)
    PROCEDURE test_ins_categorie;

    --%test(Tester l insertion d une categorie avec un nom NULL (Erreur ORA-01400))
    PROCEDURE test_ins_categorie_null;

    --%test(Tester l insertion d un doublon (Erreur 409))
    PROCEDURE test_ins_categorie_doublon;

    --%test(Tester la recuperation get_categorie par ID)
    PROCEDURE test_get_categorie_par_id;

    --%test(Tester la recuperation get_categorie avec un ID inexistant (Erreur 404))
    PROCEDURE test_get_categorie_inexistant;

    --%test(Tester la mise a jour d une categorie)
    PROCEDURE test_upd_categorie;

    --%test(Tester la mise a jour avec un ID NULL (Erreur 400))
    PROCEDURE test_upd_categorie_null;

    --%test(Tester la mise a jour avec un ID inexistant (Erreur 404))
    PROCEDURE test_upd_categorie_inexistant;

    --%test(Tester la suppression d une categorie)
    PROCEDURE test_del_categorie;

    --%test(Tester la suppression d un ID inexistant (Erreur -2))
    PROCEDURE test_del_categorie_inexistant;

    --%test(Tester la suppression d une categorie utilisee (Erreur 409))
    PROCEDURE test_del_categorie_utilisee;

END test_categorie_tapi;

/
SHOW ERRORS;

EXIT;
