

USE tp_livraison_moto;
 
-- ---------------------------------------------------------------------
-- 1. Liste par jour des motos et du livreur correspondant
--    a. kilomètres effectués
--    b. montant recette
--    c. montant carburant
-- ---------------------------------------------------------------------
SELECT
    DATE(t.debut_date)               AS jour,
    m.num_moto                       AS moto,
    l.nom_livreur                    AS livreur,
    SUM(2 * d.distance)              AS kilometres_effectues,
    SUM(t.recette_livraison)         AS montant_recette,
    SUM(t.montant_carburant)         AS montant_carburant
FROM tournees t
JOIN motos             m ON m.id_moto               = t.id_moto
JOIN livreurs          l ON l.id_livreur            = t.id_livreur
JOIN distance_tournees d ON d.id_distance_tournees  = t.id_distance_tournees
GROUP BY DATE(t.debut_date), m.id_moto, m.num_moto, l.id_livreur, l.nom_livreur
ORDER BY jour, m.num_moto, l.nom_livreur;
 
 
-- ---------------------------------------------------------------------
-- 2. Total du montant bénéfice par moto (bénéfice = recette - carburant)
-- ---------------------------------------------------------------------
SELECT
    m.num_moto                                              AS moto,
    SUM(t.recette_livraison)                                AS total_recette,
    SUM(t.montant_carburant)                                AS total_carburant,
    SUM(t.recette_livraison - t.montant_carburant)          AS total_benefice
FROM motos m
LEFT JOIN tournees t ON t.id_moto = m.id_moto
GROUP BY m.id_moto, m.num_moto
ORDER BY total_benefice DESC;
 
 
-- ---------------------------------------------------------------------
-- 3. Total du montant bénéfice par jour
-- ---------------------------------------------------------------------
SELECT
    DATE(t.debut_date)                                      AS jour,
    SUM(t.recette_livraison)                                AS total_recette,
    SUM(t.montant_carburant)                                AS total_carburant,
    SUM(t.recette_livraison - t.montant_carburant)          AS total_benefice
FROM tournees t
GROUP BY DATE(t.debut_date)
ORDER BY jour;
 
 
-- ---------------------------------------------------------------------
-- 4. Tournées les plus rentables par jour
-- ---------------------------------------------------------------------
SELECT
    DATE(t.debut_date)                                      AS jour,
    t.id_tournees                                           AS tournee,
    m.num_moto                                              AS moto,
    l.nom_livreur                                           AS livreur,
    dep.nom_depot                                           AS depot,
    z.nom_zone_livraison                                    AS zone,
    t.recette_livraison                                     AS recette,
    t.montant_carburant                                     AS carburant,
    (t.recette_livraison - t.montant_carburant)             AS benefice
FROM tournees t
JOIN motos             m   ON m.id_moto              = t.id_moto
JOIN livreurs          l   ON l.id_livreur           = t.id_livreur
JOIN distance_tournees d   ON d.id_distance_tournees = t.id_distance_tournees
JOIN depots            dep ON dep.id_depot           = d.id_depot
JOIN zones_livraison   z   ON z.id_zone_livraison    = d.id_zone_livraison
WHERE (t.recette_livraison - t.montant_carburant) = (
    SELECT MAX(t2.recette_livraison - t2.montant_carburant)
    FROM tournees t2
    WHERE DATE(t2.debut_date) = DATE(t.debut_date)
)
ORDER BY jour, benefice DESC, t.id_tournees;
 