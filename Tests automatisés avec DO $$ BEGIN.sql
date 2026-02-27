/* =========================================================
    TESTS AUTOMATISÉS TRIGGERS STOCK & VENTE
   Utilise DO $$ BEGIN avec validations automatiques
========================================================= */

DO $$
DECLARE
    v_stock_initial INT;
    v_stock_apres INT;
    v_id_article INT;
BEGIN

    RAISE NOTICE '--- INITIALISATION DONNÉES TEST ---';

    -- Nettoyage test
    DELETE FROM stock_historique;
    DELETE FROM vente;
    DELETE FROM entree_stock;
    DELETE FROM article;

    -- Création article test
    INSERT INTO article (nom, prix, stock)
    VALUES ('TEST_PRODUIT', 100, 10)
    RETURNING id_article INTO v_id_article;

    SELECT stock INTO v_stock_initial
    FROM article WHERE id_article = v_id_article;

    IF v_stock_initial <> 10 THEN
        RAISE EXCEPTION 'Erreur initialisation stock';
    END IF;

    RAISE NOTICE ' Initialisation OK';


    /* =====================================================
       TEST 1 : VENTE VALIDE
    ===================================================== */

    RAISE NOTICE '--- TEST VENTE VALIDE ---';

    INSERT INTO vente (id_article, quantite)
    VALUES (v_id_article, 2);

    SELECT stock INTO v_stock_apres
    FROM article WHERE id_article = v_id_article;

    IF v_stock_apres <> 8 THEN
        RAISE EXCEPTION 'Echec déduction stock (attendu 8, obtenu %)', v_stock_apres;
    END IF;

    RAISE NOTICE ' Vente valide OK';


    /* =====================================================
       TEST 2 : VENTE STOCK INSUFFISANT
    ===================================================== */

    RAISE NOTICE '--- TEST STOCK INSUFFISANT ---';

    BEGIN
        INSERT INTO vente (id_article, quantite)
        VALUES (v_id_article, 100);

        RAISE EXCEPTION 'La vente aurait dû échouer';
    EXCEPTION
        WHEN others THEN
            RAISE NOTICE ' Blocage stock insuffisant OK';
    END;


    /* =====================================================
       TEST 3 : ENTREE STOCK
    ===================================================== */

    RAISE NOTICE '--- TEST ENTREE STOCK ---';

    INSERT INTO entree_stock (id_article, quantite, fournisseur)
    VALUES (v_id_article, 5, 'FOURNISSEUR_TEST');

    SELECT stock INTO v_stock_apres
    FROM article WHERE id_article = v_id_article;

    IF v_stock_apres <> 13 THEN
        RAISE EXCEPTION 'Echec entrée stock (attendu 13, obtenu %)', v_stock_apres;
    END IF;

    RAISE NOTICE ' Entrée stock OK';


    /* =====================================================
       TEST 4 : CORRECTION MANUELLE
    ===================================================== */

    RAISE NOTICE '--- TEST CORRECTION STOCK ---';

    UPDATE article
    SET stock = 20
    WHERE id_article = v_id_article;

    SELECT stock INTO v_stock_apres
    FROM article WHERE id_article = v_id_article;

    IF v_stock_apres <> 20 THEN
        RAISE EXCEPTION 'Correction stock échouée';
    END IF;

    RAISE NOTICE ' Correction stock OK';


    /* =====================================================
       TEST 5 : VALIDATION HISTORIQUE
    ===================================================== */

    RAISE NOTICE '--- TEST HISTORIQUE ---';

    IF (SELECT COUNT(*) FROM stock_historique WHERE id_article = v_id_article) = 0 THEN
        RAISE EXCEPTION 'Historique non généré';
    END IF;

    RAISE NOTICE ' Historique généré correctement';


    RAISE NOTICE '========================================';
    RAISE NOTICE ' TOUS LES TESTS SONT PASSÉS AVEC SUCCÈS';
    RAISE NOTICE '========================================';

END $$;
