# Library Network Database – PostgreSQL

## Contexte académique

Projet réalisé en **SI3 – Semestre 5** à Polytech Nice-Sophia dans le cadre du module Bases de Données Relationnelles.

Travail réalisé en **groupe de 3**.

Cette version publique correspond à un **snapshot stable du projet final**, incluant le schéma, les scripts SQL et les requêtes principales.

---

## Objectif du projet

Concevoir et implémenter une **base de données relationnelle centralisée** pour une chaîne de bibliothèques interconnectées.

Le système permet de :

* centraliser la gestion des bibliothèques du réseau,
* gérer les abonnés et leur historique,
* suivre les exemplaires physiques des ouvrages,
* gérer prêts, retours, réservations et transferts inter-bibliothèques,
* organiser des événements et suivre la participation,
* produire des requêtes analytiques avancées.

Le SGBD utilisé est **PostgreSQL**.

---

## Modélisation conceptuelle (Modèle EA)

Le modèle Entité–Association comprend notamment les entités suivantes :

* Bibliothèque
* Abonné
* Ouvrage
* Exemplaire
* Collection
* Événement

Les principales relations modélisées incluent :

* INSCRIRE (Abonné – Bibliothèque)
* POSSEDER (Ouvrage – Exemplaire)
* LOCALISER (Exemplaire – Bibliothèque)
* EMPRUNTER (Abonné – Exemplaire)
* RESERVER (Abonné – Ouvrage)
* TRANSFERER (Bibliothèque – Exemplaire)
* PARTICIPER (Abonné – Événement)
* ACCUEILLIR (Bibliothèque – Événement)
* CLASSER (Collection – Ouvrage)

Les cardinalités ont été définies précisément (ex : un abonné peut emprunter au maximum 4 ouvrages simultanément, un exemplaire appartient à une seule bibliothèque à un instant donné, etc.) conformément aux règles métier décrites dans le cahier des charges .

Le schéma EA complet est disponible dans le dépôt.

---

## Schéma relationnel et normalisation

Le schéma relationnel a été construit à partir du modèle EA en respectant :

* les clés primaires et étrangères,
* les contraintes d’intégrité référentielle,
* les contraintes métier (via CHECK, triggers, etc.),
* la normalisation jusqu’à la **3NF**.

Les décisions de modélisation prennent en compte :

* la gestion des volumes importants (plusieurs bibliothèques, milliers d’ouvrages),
* l’unicité réseau des abonnés,
* la traçabilité des transferts (date de départ / date d’arrivée),
* la séparation claire entre Ouvrage (référence logique) et Exemplaire (instance physique).

---

## Règles métier implémentées

Exemples de règles respectées dans la base :

* Durée de prêt par défaut : 3 semaines.
* Maximum 4 emprunts simultanés par abonné.
* Interdiction d’emprunter en cas de retard.
* Réservations limitées.
* Transferts regroupés 3 fois par semaine.
* Un exemplaire est toujours localisé dans une seule bibliothèque à un instant donné.
* Les bibliothèques sont équivalentes (pas de hiérarchie).

Ces contraintes sont traduites au niveau du modèle relationnel via :

* contraintes d’intégrité,
* triggers,
* requêtes de vérification.

---

## Requêtes avancées

Le projet inclut plusieurs requêtes complexes permettant notamment de répondre aux questions suivantes (issues du cahier des charges ) :

* Identifier les ouvrages disponibles pouvant être transférés vers une bibliothèque donnée.
* Détecter les abonnés en retard et mesurer la fréquence des retards.
* Analyser les ouvrages ou collections les plus populaires par région.
* Étudier les délais moyens de transfert.
* Identifier les ouvrages les plus souvent transférés.
* Analyser la participation aux événements.

Certaines requêtes utilisent :

* des agrégations avancées,
* des sous-requêtes,
* des jointures multiples,
* des CTE (Common Table Expressions),
* des requêtes analytiques.

---

## Structure du dépôt

* `create_tables_biblio2.sql` : création du schéma
* `insert_data_biblio2.sql` : jeu de données de test
* `requetesBiblio.sql` : requêtes principales
* `tests_requetes_biblio2.sql` : scénarios de validation
* `ModeleEA` : modèle entité–association
* `SchemaRelationnel` : schéma relationnel final

---

## Compétences mises en œuvre

* Modélisation conceptuelle (EA)
* Passage EA → relationnel
* Normalisation jusqu’à la 3NF
* Gestion des contraintes métier complexes
* Conception de requêtes analytiques
* Travail collaboratif avec versioning Git

