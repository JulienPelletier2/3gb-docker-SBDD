CREATE OR REPLACE package body test_commande_tapi
is

   g_mode_test       constant varchar2(1) := 'O';
   g_user_id         constant commande.utilisateur_id_user%type := 1;
   g_com_avec_lignes constant commande.id_commande%type := 1;

   procedure rollback_apres_test is
   begin
      rollback;
   end rollback_apres_test;

   function creer_commande_test return commande.id_commande%type is
      l_rep varchar2(4000);
   begin
      l_rep := commande_tapi.ins_commande(
         p_prix_total          => 45.50,
         p_date_livraison      => trunc(sysdate) + 5,
         p_status              => 'EN_COURS',
         p_utilisateur_id_user => g_user_id,
         p_date_creation       => trunc(sysdate),
         p_test                => g_mode_test
      );
      return to_number(json_value(l_rep, '$.data.id'));
   end creer_commande_test;

   procedure test_ins_get is
      l_id_com   commande.id_commande%type;
      l_json_get varchar2(4000);
      l_code     number;
   begin
      l_id_com := creer_commande_test;
      ut.expect(l_id_com).to_be_greater_or_equal(100);

      l_json_get := commande_tapi.get_commande(l_id_com);
      l_code     := to_number(json_value(l_json_get, '$.meta.statusCode'));
      ut.expect(l_code).to_equal(200);
      ut.expect(to_number(json_value(l_json_get, '$.data[0].attributes.prixTotal'))).to_equal(45.50);
      ut.expect(json_value(l_json_get, '$.data[0].attributes.status')).to_equal('EN_COURS');
   end test_ins_get;

   procedure test_ins_null is
      l_rep      varchar2(4000);
      l_code     number;
      l_err_code number;
   begin
      l_rep      := commande_tapi.ins_commande(null, trunc(sysdate) + 5, 'EN_COURS', g_user_id, trunc(sysdate), g_mode_test);
      l_code     := to_number(json_value(l_rep, '$.errors[0].status'));
      l_err_code := to_number(json_value(l_rep, '$.errors[0].code'));
      ut.expect(l_code).to_equal(400);
      ut.expect(l_err_code).to_equal(-1400);
   end test_ins_null;

   procedure test_ins_invalide is
      l_rep  varchar2(4000);
      l_code number;
   begin
      l_rep  := commande_tapi.ins_commande(0, trunc(sysdate) + 5, 'EN_COURS', g_user_id, trunc(sysdate), g_mode_test);
      l_code := to_number(json_value(l_rep, '$.errors[0].status'));
      ut.expect(l_code).to_equal(400);

      l_rep  := commande_tapi.ins_commande(50.00, trunc(sysdate) - 2, 'EN_COURS', g_user_id, trunc(sysdate), g_mode_test);
      l_code := to_number(json_value(l_rep, '$.errors[0].status'));
      ut.expect(l_code).to_equal(400);
   end test_ins_invalide;

   procedure test_ins_user_inexistant is
      l_rep  varchar2(4000);
      l_code number;
   begin
      l_rep  := commande_tapi.ins_commande(50.00, trunc(sysdate) + 2, 'EN_COURS', -99999, trunc(sysdate), g_mode_test);
      l_code := to_number(json_value(l_rep, '$.errors[0].status'));
      ut.expect(l_code).to_equal(404);
   end test_ins_user_inexistant;

   procedure test_get_null is
      l_rep  varchar2(4000);
      l_code number;
   begin
      l_rep  := commande_tapi.get_commande(p_id_commande => null, p_limite => 1);
      l_code := to_number(json_value(l_rep, '$.meta.statusCode'));
      ut.expect(l_code).to_equal(200);
   end test_get_null;

   procedure test_get_non_trouve is
      l_rep      varchar2(4000);
      l_code     number;
      l_err_code number;
   begin
      l_rep      := commande_tapi.get_commande(-99999);
      l_code     := to_number(json_value(l_rep, '$.errors[0].status'));
      l_err_code := to_number(json_value(l_rep, '$.errors[0].code'));
      ut.expect(l_code).to_equal(404);
      ut.expect(l_err_code).to_equal(-20001);
   end test_get_non_trouve;

   procedure test_upd is
      l_id_com   commande.id_commande%type := creer_commande_test;
      l_json_upd varchar2(4000);
      l_code     number;
   begin
      l_json_upd := commande_tapi.upd_commande(
         p_id_commande => l_id_com,
         p_prix_total  => 120.00,
         p_status      => 'LIVRÉE',
         p_test        => g_mode_test
      );
      l_code := to_number(json_value(l_json_upd, '$.meta.statusCode'));
      ut.expect(l_code).to_equal(200);
      ut.expect(to_number(json_value(l_json_upd, '$.data.attributes.prixTotal'))).to_equal(120.00);
      ut.expect(json_value(l_json_upd, '$.data.attributes.status')).to_equal('LIVRÉE');
   end test_upd;

   procedure test_upd_invalide is
      l_id_com commande.id_commande%type;
      l_rep    varchar2(4000);
      l_code   number;
   begin
      l_rep  := commande_tapi.upd_commande(null, 120.00, p_test => g_mode_test);
      l_code := to_number(json_value(l_rep, '$.errors[0].status'));
      ut.expect(l_code).to_equal(400);

      l_id_com := creer_commande_test;
      l_rep    := commande_tapi.upd_commande(l_id_com, -10.00, p_test => g_mode_test);
      l_code   := to_number(json_value(l_rep, '$.errors[0].status'));
      ut.expect(l_code).to_equal(400);

      l_id_com := creer_commande_test;
      l_rep    := commande_tapi.upd_commande(l_id_com, p_date_livraison => trunc(sysdate) - 5, p_test => g_mode_test);
      l_code   := to_number(json_value(l_rep, '$.errors[0].status'));
      ut.expect(l_code).to_equal(400);
   end test_upd_invalide;

   procedure test_upd_non_trouve is
      l_id_com commande.id_commande%type;
      l_rep    varchar2(4000);
      l_code   number;
   begin
      l_rep  := commande_tapi.upd_commande(-99999, 120.00, p_test => g_mode_test);
      l_code := to_number(json_value(l_rep, '$.errors[0].status'));
      ut.expect(l_code).to_equal(404);

      l_id_com := creer_commande_test;
      l_rep    := commande_tapi.upd_commande(l_id_com, p_utilisateur_id_user => -99999, p_test => g_mode_test);
      l_code   := to_number(json_value(l_rep, '$.errors[0].status'));
      ut.expect(l_code).to_equal(404);
   end test_upd_non_trouve;

   procedure test_del is
      l_id_com   commande.id_commande%type := creer_commande_test;
      l_json_del varchar2(4000);
      l_json_get varchar2(4000);
      l_code     number;
   begin
      l_json_del := commande_tapi.del_commande(l_id_com, g_mode_test);
      l_code     := to_number(json_value(l_json_del, '$.meta.statusCode'));
      ut.expect(l_code).to_equal(200);

      l_json_get := commande_tapi.get_commande(l_id_com);
      l_code     := to_number(json_value(l_json_get, '$.errors[0].status'));
      ut.expect(l_code).to_equal(404);
   end test_del;

   procedure test_del_null is
      l_rep  varchar2(4000);
      l_code number;
   begin
      l_rep  := commande_tapi.del_commande(null, g_mode_test);
      l_code := to_number(json_value(l_rep, '$.errors[0].status'));
      ut.expect(l_code).to_equal(400);
   end test_del_null;

   procedure test_del_non_trouve is
      l_rep  varchar2(4000);
      l_code number;
   begin
      l_rep  := commande_tapi.del_commande(-99999, g_mode_test);
      l_code := to_number(json_value(l_rep, '$.errors[0].status'));
      ut.expect(l_code).to_equal(404);
   end test_del_non_trouve;

   procedure test_del_avec_lignes is
      l_rep  varchar2(4000);
      l_code number;
   begin
      l_rep  := commande_tapi.del_commande(g_com_avec_lignes, g_mode_test);
      l_code := to_number(json_value(l_rep, '$.errors[0].status'));
      ut.expect(l_code).to_equal(409);
   end test_del_avec_lignes;

end test_commande_tapi;
/
SHOW ERRORS;

EXIT;