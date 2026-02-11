-- TESTS DES REQUÊTES

------------------------------------------------
-- Tests Requête 1 :
-- Vérifier que seuls les exemplaires réellement transférables
-- sont retournés par la requête principale
------------------------------------------------

-- Test 1.1 : Vérifier que l’abonné existe et n’est pas pénalisé
SELECT *
FROM ABONNE
WHERE id_abonne = 2
  AND penalise = FALSE;


-- Test 1.2 : Vérifier le nombre de réservations actives
SELECT COUNT(*) AS nb_reservations_actives
FROM RESERVER
WHERE id_abonne = 2
  AND statut = 'active';


-- Test 1.3 : Lister les exemplaires empruntés
SELECT e.id_exemplaire
FROM EXEMPLAIRE e
JOIN EMPRUNTER em ON em.id_exemplaire = e.id_exemplaire
WHERE em.date_retour_effective IS NULL;


-- Test 1.4 : Lister les exemplaires en cours de transfert
SELECT e.id_exemplaire
FROM EXEMPLAIRE e
JOIN TRANSFERER t ON t.id_exemplaire = e.id_exemplaire
WHERE t.date_arrivee IS NULL;


-- Test 1.5 : Lister les exemplaires réellement transférables
SELECT
    e.id_exemplaire,
    o.titre,
    o.auteur,
    b.nom AS bibliotheque_source
FROM EXEMPLAIRE e
JOIN OUVRAGE o ON o.ISBN = e.ISBN
JOIN BIBLIOTHEQUE b ON b.id_bibliotheque = e.id_bibliotheque
WHERE e.etat = 'disponible'
  AND e.id_bibliotheque <> 1
  AND NOT EXISTS (
      SELECT 1
      FROM EMPRUNTER em
      WHERE em.id_exemplaire = e.id_exemplaire
        AND em.date_retour_effective IS NULL
  )
  AND NOT EXISTS (
      SELECT 1
      FROM TRANSFERER t
      WHERE t.id_exemplaire = e.id_exemplaire
        AND t.date_arrivee IS NULL
  );


-- Test 1.6 : Résultat final : ouvrages transférables pour l’abonné
SELECT DISTINCT
    o.ISBN,
    o.titre,
    o.auteur
FROM OUVRAGE o
JOIN EXEMPLAIRE e ON e.ISBN = o.ISBN
WHERE e.etat = 'disponible'
  AND e.id_bibliotheque <> 1
  AND NOT EXISTS (
      SELECT 1
      FROM EMPRUNTER em
      WHERE em.id_exemplaire = e.id_exemplaire
        AND em.date_retour_effective IS NULL
  )
  AND NOT EXISTS (
      SELECT 1
      FROM TRANSFERER t
      WHERE t.id_exemplaire = e.id_exemplaire
        AND t.date_arrivee IS NULL
  )
  AND EXISTS (
      SELECT 1
      FROM ABONNE a
      WHERE a.id_abonne = 2
        AND a.penalise = FALSE
  )
  AND (
      SELECT COUNT(*)
      FROM RESERVER r
      WHERE r.id_abonne = 2
        AND r.statut = 'active'
  ) < 4;



------------------------------------------------
-- Tests Requête 2 :
-- Vérifier l’intégration correcte d’une nouvelle bibliothèque
------------------------------------------------

-- Test 2.1 : vérifier que la bibliothèque a bien été créée
SELECT *
FROM BIBLIOTHEQUE
WHERE nom = 'Bibliothèque Louis Nucéra';


-- Test 2.2 : vérifier que l’ouvrage existe bien dans le réseau
SELECT *
FROM OUVRAGE
WHERE ISBN = '9782070360024';


-- Test 2.3 : vérifier que l’exemplaire est bien rattaché
-- à la nouvelle bibliothèque
SELECT e.*
FROM EXEMPLAIRE e
JOIN BIBLIOTHEQUE b ON e.id_bibliotheque = b.id_bibliotheque
WHERE b.nom = 'Bibliothèque Louis Nucéra'
  AND e.ISBN = '9782070360024';



------------------------------------------------
-- Tests Requête 3 :
-- Cohérence des transferts et des délais
------------------------------------------------

-- Test 3.1 : vérifier qu’aucun transfert n’a une date incohérente
SELECT *
FROM TRANSFERER
WHERE date_arrivee IS NOT NULL
  AND date_arrivee < date_depart;


-- Test 3.2 : calcul du nombre et du délai moyen de transfert
-- pour un ouvrage donné
SELECT
    COUNT(t.id_transfert) AS nb_transferts,
    AVG(t.date_arrivee - t.date_depart) AS delai_moyen
FROM TRANSFERER t
JOIN EXEMPLAIRE e ON t.id_exemplaire = e.id_exemplaire
WHERE e.ISBN = '9782070360024'
  AND t.date_arrivee IS NOT NULL;


-- Test 3.3 : vérifier quels ouvrages ont plus d’un transfert
SELECT ISBN, COUNT(*)
FROM (
    SELECT o.ISBN
    FROM TRANSFERER t
    JOIN EXEMPLAIRE e ON t.id_exemplaire = e.id_exemplaire
    JOIN OUVRAGE o ON e.ISBN = o.ISBN
    WHERE t.date_arrivee IS NOT NULL
    GROUP BY o.ISBN
) t
GROUP BY ISBN
HAVING COUNT(*) > 1;




------------------------------------------------
-- Tests Requête 4 :
-- Retards de restitution
------------------------------------------------

-- Ajout d’une contrainte pour garantir la cohérence des dates
ALTER TABLE EMPRUNTER
ADD CONSTRAINT check_dates_retour
CHECK (
    date_retour_effective IS NULL
    OR date_retour_effective >= date_retour_prevue
);


-- Test 4.1 : vérifier qu’aucun retour n’est antérieur à la date prévue
SELECT *
FROM EMPRUNTER
WHERE date_retour_effective IS NOT NULL
  AND date_retour_effective < date_retour_prevue;


-- Test 4.2 : vérifier que seuls les abonnés réellement en retard apparaissent
SELECT 
    a.id_abonne,
    COUNT(*) AS frequence_infraction
FROM EMPRUNTER e
JOIN ABONNE a ON e.id_abonne = a.id_abonne
WHERE e.date_retour_effective IS NOT NULL
  AND e.date_retour_effective > e.date_retour_prevue
GROUP BY a.id_abonne
HAVING COUNT(*) <= 0;



------------------------------------------------
-- Tests Requête 5 :
-- Participation aux événements
------------------------------------------------

-- Test 5.1 : vérifier les participations existantes
SELECT a.id_abonne, ev.type
FROM ABONNE a
JOIN PARTICIPER p ON a.id_abonne = p.id_abonne
JOIN EVENEMENT ev ON p.id_evenement = ev.id_evenement;


-- Test 5.2 : abonnés n’ayant participé à aucun événement
SELECT a.id_abonne
FROM ABONNE a
LEFT JOIN PARTICIPER p ON a.id_abonne = p.id_abonne
WHERE p.id_evenement IS NULL;


-- Test 5.3 : vérifier qu’un abonné ne participe pas deux fois
-- au même événement
SELECT ev.id_evenement, a.id_abonne, COUNT(*)
FROM EVENEMENT ev
JOIN PARTICIPER p ON ev.id_evenement = p.id_evenement
JOIN ABONNE a ON p.id_abonne = a.id_abonne
GROUP BY ev.id_evenement, a.id_abonne
HAVING COUNT(*) > 1;


-- Test 5.4 : événements auxquels participe un abonné donné
SELECT ev.id_evenement, ev.type
FROM PARTICIPER p
JOIN EVENEMENT ev ON p.id_evenement = ev.id_evenement
WHERE p.id_abonne = 1;



------------------------------------------------
-- Tests Requête 6 :
-- Popularité des ouvrages et collections par région
------------------------------------------------

-- Vérifier que seuls les emprunts de la région cible sont pris en compte
SELECT em.id_emprunt
FROM EMPRUNTER em
JOIN ABONNE a ON em.id_abonne = a.id_abonne
JOIN BIBLIOTHEQUE b ON a.id_bibliotheque = b.id_bibliotheque
WHERE b.region <> 'Provence-Alpes-Cote d''Azur';


-- Vérifier l’intégrité ISBN
SELECT DISTINCT e.ISBN
FROM EMPRUNTER em
JOIN EXEMPLAIRE e ON em.id_exemplaire = e.id_exemplaire
WHERE e.ISBN NOT IN (
    SELECT ISBN FROM OUVRAGE
);


-- Vérifier l’intégrité des collections
SELECT DISTINCT o.id_collection
FROM OUVRAGE o
WHERE o.id_collection NOT IN (
    SELECT id_collection FROM COLLECTION
);


-- Vérification du classement des ouvrages
SELECT
    o.ISBN,
    o.titre,
    COUNT(em.id_emprunt) AS nombre_emprunts
FROM EMPRUNTER em
JOIN EXEMPLAIRE e ON em.id_exemplaire = e.id_exemplaire
JOIN OUVRAGE o ON e.ISBN = o.ISBN
JOIN ABONNE a ON em.id_abonne = a.id_abonne
JOIN BIBLIOTHEQUE b ON a.id_bibliotheque = b.id_bibliotheque
WHERE b.region = 'Provence-Alpes-Cote d''Azur'
GROUP BY o.ISBN, o.titre
ORDER BY nombre_emprunts DESC;


-- Vérification du classement des collections
SELECT id_collection, COUNT(*) AS nb_emprunts
FROM (
    SELECT c.id_collection
    FROM EMPRUNTER em
    JOIN EXEMPLAIRE e ON em.id_exemplaire = e.id_exemplaire
    JOIN OUVRAGE o ON e.ISBN = o.ISBN
    JOIN COLLECTION c ON o.id_collection = c.id_collection
    JOIN ABONNE a ON em.id_abonne = a.id_abonne
    JOIN BIBLIOTHEQUE b ON a.id_bibliotheque = b.id_bibliotheque
    WHERE b.region = 'Provence-Alpes-Cote d''Azur'
) t
GROUP BY id_collection
HAVING COUNT(*) > 1;

------------------------------------------------
-- Tests Requête 7 :
-- Optimisation des coûts logistiques
------------------------------------------------

-- Test 7.1 : Transferts longs à surveiller (pondérés par volume)
SELECT
    t.id_transfert,
    b1.nom AS depart,
    b2.nom AS arrivee,
    t.date_depart,
    t.date_arrivee,
    t.id_exemplaire,
    t.date_arrivee - t.date_depart AS delai
FROM TRANSFERER t
JOIN BIBLIOTHEQUE b1 ON t.id_bibliotheque_depart = b1.id_bibliotheque
JOIN BIBLIOTHEQUE b2 ON t.id_bibliotheque_arrivee = b2.id_bibliotheque
WHERE t.date_arrivee IS NOT NULL
ORDER BY delai DESC, t.id_exemplaire DESC
LIMIT 10;


-- Test 7.2 : Liaisons fréquentes pour regroupement (pondérées par volume)
SELECT
    b1.nom AS depart,
    b2.nom AS arrivee,
    COUNT(t.id_transfert) AS nb_transferts,
    COUNT(t.id_exemplaire) AS nb_exemplaires
FROM TRANSFERER t
JOIN BIBLIOTHEQUE b1 ON t.id_bibliotheque_depart = b1.id_bibliotheque
JOIN BIBLIOTHEQUE b2 ON t.id_bibliotheque_arrivee = b2.id_bibliotheque
WHERE t.date_arrivee IS NOT NULL
GROUP BY b1.nom, b2.nom
HAVING COUNT(t.id_exemplaire) > 1
ORDER BY nb_exemplaires DESC, nb_transferts DESC;


-- Test 7.3 : Flux par région (pondérés par volume et délai)
SELECT
    b1.region AS region_depart,
    b2.region AS region_arrivee,
    COUNT(t.id_transfert) AS nb_transferts,
    COUNT(t.id_exemplaire) AS nb_exemplaires,
    AVG(t.date_arrivee - t.date_depart) AS delai_moyen,
    COUNT(t.id_exemplaire) / NULLIF(AVG(t.date_arrivee - t.date_depart),0) AS priorite_logistique_ponderee
FROM TRANSFERER t
JOIN BIBLIOTHEQUE b1 ON t.id_bibliotheque_depart = b1.id_bibliotheque
JOIN BIBLIOTHEQUE b2 ON t.id_bibliotheque_arrivee = b2.id_bibliotheque
WHERE t.date_arrivee IS NOT NULL
GROUP BY b1.region, b2.region
ORDER BY priorite_logistique_ponderee DESC, nb_exemplaires DESC;


------------------------------------------------
-- Tests Requête 7 / 8 :
-- Cohérence des transferts
------------------------------------------------

-- Transferts en cours
SELECT *
FROM TRANSFERER
WHERE date_arrivee IS NULL;


-- Analyse des délais entre deux bibliothèques
SELECT
    COUNT(*) AS nb_transferts,
    AVG(date_arrivee - date_depart) AS delai_moyen
FROM TRANSFERER
WHERE id_bibliotheque_depart = 4
  AND id_bibliotheque_arrivee = 3
  AND date_arrivee IS NOT NULL;


-- Vérifier les flux fréquents
SELECT
    b1.nom, b2.nom, COUNT(*)
FROM TRANSFERER t
JOIN BIBLIOTHEQUE b1 ON t.id_bibliotheque_depart = b1.id_bibliotheque
JOIN BIBLIOTHEQUE b2 ON t.id_bibliotheque_arrivee = b2.id_bibliotheque
WHERE t.date_arrivee IS NOT NULL
GROUP BY b1.nom, b2.nom
HAVING COUNT(*) > 1;


-- Vérification des délais individuels
SELECT
    id_transfert,
    date_arrivee - date_depart AS delai
FROM TRANSFERER
WHERE date_arrivee IS NOT NULL;

------------------------------------------------
-- Contraintes d’intégrité sur TRANSFERER
------------------------------------------------

-- Les dates doivent être cohérentes
ALTER TABLE TRANSFERER
ADD CONSTRAINT check_dates_transfert
CHECK (date_depart < date_arrivee);


-- Les bibliothèques de départ et d’arrivée doivent être différentes
ALTER TABLE TRANSFERER
ADD CONSTRAINT check_bibliotheques_differentes
CHECK (id_bibliotheque_depart <> id_bibliotheque_arrivee);


-- Test final de validation
SELECT *
FROM TRANSFERER
WHERE date_depart >= date_arrivee
   OR id_bibliotheque_depart = id_bibliotheque_arrivee;



------------------------------------------------
-- Tests Requête 9 :
-- Vérification du trigger de mise à jour automatique
------------------------------------------------

-- Insertion d’un transfert test
INSERT INTO TRANSFERER
(date_depart, date_arrivee,
 id_bibliotheque_depart, id_bibliotheque_arrivee,
 id_exemplaire)
VALUES
('2026-03-30', '2026-04-01', 5, 3, 5);


-- Vérifier que la bibliothèque de l’exemplaire
-- a été mise à jour automatiquement
SELECT id_exemplaire, id_bibliotheque
FROM EXEMPLAIRE
WHERE id_exemplaire = 5;
