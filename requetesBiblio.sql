
----------------------------- Requete 1  : 
/*Quels ouvrages sont disponibles dans le réseau 
et peuvent être transférés à une bibliothèque donnée 
pour un abonné spécifique ?
*/
SELECT DISTINCT
    o.ISBN,
    o.titre,
    o.auteur
FROM OUVRAGE o
JOIN EXEMPLAIRE e ON e.ISBN = o.ISBN
WHERE
    /* 1. Exemplaire disponible */
    e.etat = 'disponible'

    /* 2. Abonné existant et non pénalisé */
    AND EXISTS (
        SELECT 1
        FROM ABONNE a
        WHERE a.id_abonne = 2
          AND a.penalise = FALSE
    )

    /* 3. Maximum 4 réservations actives */
    AND (
        SELECT COUNT(*)
        FROM RESERVER r
        WHERE r.id_abonne = 2
          AND r.statut = 'active'
    ) < 4

    /* 4. Exemplaire dans une autre bibliothèque */
    AND e.id_bibliotheque <> 1

    /* 5. Pas emprunté */
    AND NOT EXISTS (
        SELECT 1
        FROM EMPRUNTER em
        WHERE em.id_exemplaire = e.id_exemplaire
          AND em.date_retour_effective IS NULL
    )

    /* 6. Pas en cours de transfert */
    AND NOT EXISTS (
        SELECT 1
        FROM TRANSFERER t
        WHERE t.id_exemplaire = e.id_exemplaire
          AND t.date_arrivee IS NULL
    );

--------------------------------------Requête 2 : 
/*Comment gérer l’intégration d’une nouvelle bibliothèque
 au réseau et l’attribution de ses ressources ?*/

-- 1 Ajouter une nouvelle bibliothèque du réseau
INSERT INTO BIBLIOTHEQUE (nom, ville, region)
VALUES (
    'Bibliothèque Louis Nucéra',
    'Nice',
    'Provence-Alpes-Cote d''Azur'
);

-- 2️ Ajouter un ouvrage au réseau s’il n’existe pas déjà
INSERT INTO OUVRAGE (ISBN, titre, auteur, date_parution)
VALUES ('9782070360024', 'L’Étranger', 'Albert Camus', '1942-01-01')
ON CONFLICT (ISBN) DO NOTHING;

-- 3️ Ajouter un exemplaire de cet ouvrage à la nouvelle bibliothèque
INSERT INTO EXEMPLAIRE (
    etat,
    salle,
    rayon,
    etagere,
    id_bibliotheque,
    ISBN
)
SELECT
    'Neuf',
    'Salle principale',
    'Rayon Littérature',
    'Étagère 3',
    id_bibliotheque,
    '9782070360024'
FROM BIBLIOTHEQUE
WHERE nom = 'Bibliothèque Louis Nucéra';


--------------------------------Requête 3 :  
/*Quels ouvrages sont fréquemment transférés entre 
bibliothèques et quels délais sont associés ?

Un transfert concerne un exemplaire.
Un exemplaire correspond à un ouvrage (ISBN) 
Le délai = date_arrivee - date_depart
“Fréquemment transféré” = nombre élevé de transferts
On utilise la fonction d’aggrégation COUNT()
*/
SELECT 
    o.ISBN,
    o.titre,
    o.auteur,
    COUNT(t.id_transfert) AS nombre_transferts, --nombre de transferts par ouvrage
    AVG(t.date_arrivee - t.date_depart) AS delai_moyen_transfert --délai moyen de transfert en jour
FROM TRANSFERER t
JOIN EXEMPLAIRE e ON t.id_exemplaire = e.id_exemplaire
JOIN OUVRAGE o ON e.ISBN = o.ISBN
WHERE t.date_depart IS NOT NULL
  AND t.date_arrivee IS NOT NULL
GROUP BY o.ISBN, o.titre, o.auteur
HAVING COUNT(t.id_transfert) >= 2
ORDER BY nombre_transferts DESC;

-------------------Requête 4  :
/*Quels abonnés ne respectent pas les délais de prêt
 et quelle est leur fréquence d’infraction ?

 Un emprunt est en retard si :
date_retour_effective > date_retour_prevue
mais Si date_retour_effective IS NULL, l’emprunt 
est encore en cours, on ne peut pas encore dire s’il 
est en retard.
La requête donne :
les abonnés en retard
le nombre de fois où ils ont été en retard (fréquence d’infraction)
*/

SELECT 
    a.id_abonne,
    a.nom,
    a.prenom,
    COUNT(*) AS frequence_infraction
FROM EMPRUNTER e
JOIN ABONNE a ON e.id_abonne = a.id_abonne
WHERE e.date_retour_effective IS NOT NULL
  AND e.date_retour_effective > e.date_retour_prevue
GROUP BY a.id_abonne, a.nom, a.prenom
ORDER BY frequence_infraction DESC;



---------------Requête 5  : 
/*Quels événements sont programmés dans une bibliothèque 
et quels abonnés ont déjà participé à des événements similaires ?

Pour répondre à cette question, il a fallu modifier la
table Evenement car notre relation était basée sur une 
hypothèse restrictive qui est la suivante : Un événement est 
considéré comme ayant lieu dans la bibliothèque à laquelle appartient
l’abonné participant.
On a donc décidé d’ajouter la clé étrangère id_bibliothèque dans
 EVENEMENT pour avoir un modèle plus réaliste. 
*/

SELECT DISTINCT
    ev.id_evenement,
    ev.type AS type_evenement,
    a.id_abonne,
    a.nom,
    a.prenom
FROM EVENEMENT ev
JOIN BIBLIOTHEQUE b ON ev.id_bibliotheque = b.id_bibliotheque
JOIN PARTICIPER p ON ev.id_evenement = p.id_evenement
JOIN ABONNE a ON p.id_abonne = a.id_abonne
WHERE b.nom = 'Bibliothèque Centrale'
  AND ev.type IN (
        SELECT ev2.type
        FROM PARTICIPER p2
        JOIN EVENEMENT ev2 ON p2.id_evenement = ev2.id_evenement
        WHERE p2.id_abonne = a.id_abonne
  )
ORDER BY ev.type, a.nom;



-------------------------Requête 6  : 
/*Quels ouvrages ou collections sont les plus populaires selon
 les abonnés d’une région spécifique ? 
*/
SELECT
    o.ISBN,
    o.titre,
    o.auteur,
    COUNT(em.id_emprunt) AS nombre_emprunts
FROM EMPRUNTER em
JOIN EXEMPLAIRE e ON em.id_exemplaire = e.id_exemplaire
JOIN OUVRAGE o ON e.ISBN = o.ISBN
JOIN ABONNE a ON em.id_abonne = a.id_abonne
JOIN BIBLIOTHEQUE b ON a.id_bibliotheque = b.id_bibliotheque
WHERE
    b.region = 'Provence-Alpes-Cote d''Azur'
GROUP BY
    o.ISBN, o.titre, o.auteur
ORDER BY
    nombre_emprunts DESC;


SELECT
    c.id_collection,
    c.nom AS collection,
    COUNT(em.id_emprunt) AS nombre_emprunts
FROM EMPRUNTER em
JOIN EXEMPLAIRE e ON em.id_exemplaire = e.id_exemplaire
JOIN OUVRAGE o ON e.ISBN = o.ISBN
JOIN COLLECTION c ON o.id_collection = c.id_collection
JOIN ABONNE a ON em.id_abonne = a.id_abonne
JOIN BIBLIOTHEQUE b ON a.id_bibliotheque = b.id_bibliotheque
WHERE
    b.region = 'Provence-Alpes-Cote d''Azur'
GROUP BY
    c.id_collection, c.nom
ORDER BY
    nombre_emprunts DESC;



-------------------- Requete 7 : 
/*Comment optimiser les transferts d’ouvrages pour minimiser les
 coûts logistiques 
*/
-- Analyse des transferts par liaison, avec priorité pour optimisation
SELECT
    b1.nom AS bibliotheque_depart,
    b2.nom AS bibliotheque_arrivee,
    b1.region AS region_depart,
    b2.region AS region_arrivee,
    COUNT(t.id_transfert) AS nombre_transferts,
    COUNT(t.id_exemplaire) AS nombre_exemplaires_transferts,
    AVG(t.date_arrivee - t.date_depart) AS delai_moyen,
    -- Priorité pondérée : plus il y a d’exemplaires et plus c’est rapide, plus la priorité est haute
    COUNT(t.id_exemplaire) / NULLIF(AVG(t.date_arrivee - t.date_depart), 0) AS priorite_logistique_ponderee
FROM TRANSFERER t
JOIN BIBLIOTHEQUE b1 ON t.id_bibliotheque_depart = b1.id_bibliotheque
JOIN BIBLIOTHEQUE b2 ON t.id_bibliotheque_arrivee = b2.id_bibliotheque
WHERE t.date_arrivee IS NOT NULL
GROUP BY b1.nom, b2.nom, b1.region, b2.region
ORDER BY priorite_logistique_ponderee DESC, nombre_exemplaires_transferts DESC;



------------- Requete 8 en plus : 
/*Afficher les chaînes de transferts successifs d’un exemplaire, 
avec :
bibliothèque de départ
bibliothèque d’arrivée
profondeur du transfert
*/
WITH RECURSIVE chaine_transferts AS (
    -- Cas de base : premier transfert de chaque exemplaire
    SELECT
        t.id_exemplaire,
        t.id_bibliotheque_depart AS bibliotheque_source,
        t.id_bibliotheque_arrivee AS bibliotheque_destination,
        t.date_depart,
        t.date_arrivee,
        1 AS profondeur
    FROM TRANSFERER t

    UNION ALL

    -- Étape récursive : transfert suivant
    SELECT
        ct.id_exemplaire,
        ct.bibliotheque_source,
        t.id_bibliotheque_arrivee,
        ct.date_depart,
        t.date_arrivee,
        ct.profondeur + 1
    FROM chaine_transferts ct
    JOIN TRANSFERER t
        ON t.id_exemplaire = ct.id_exemplaire
       AND t.id_bibliotheque_depart = ct.bibliotheque_destination
       AND t.date_depart > ct.date_depart
)

SELECT
    ct.id_exemplaire,
    b1.nom AS bibliotheque_depart,
    b2.nom AS bibliotheque_arrivee,
    ct.profondeur
FROM chaine_transferts ct
JOIN BIBLIOTHEQUE b1 ON b1.id_bibliotheque = ct.bibliotheque_source
JOIN BIBLIOTHEQUE b2 ON b2.id_bibliotheque = ct.bibliotheque_destination
ORDER BY ct.id_exemplaire, ct.profondeur;



-------------------Requete 9 en plus  : 
/*9 Comment garantir que la bibliothèque associée à un exemplaire
 correspond toujours à sa localisation réelle après un transfert.*/

----D’abord, la fonction du trigger (obligatoire en PostgreSQL, comme dans l’exemple des salaires du cours) :
CREATE OR REPLACE FUNCTION maj_exemplaire_apres_transfert()
RETURNS TRIGGER AS $$
BEGIN
    UPDATE EXEMPLAIRE
    SET id_bibliotheque = NEW.id_bibliotheque_arrivee
    WHERE id_exemplaire = NEW.id_exemplaire;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-----Ensuite, on crée le trigger :
CREATE TRIGGER maj_exemplaire_trigger
AFTER INSERT
ON TRANSFERER
FOR EACH ROW
EXECUTE FUNCTION maj_exemplaire_apres_transfert();











