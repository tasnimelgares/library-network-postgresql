-- BIBLIOTHEQUES
INSERT INTO BIBLIOTHEQUE (nom, ville, region) VALUES
('Bibliothèque Albert Camus', 'Antibes', 'Provence-Alpes-Cote d''Azur'),
('Bibliothèque Universitaire SophiaTech', 'Sophia Antipolis', 'Provence-Alpes-Cote d''Azur'),
('Médiathèque Romain Gary', 'Nice', 'Provence-Alpes-Cote d''Azur'),
('Médiathèque Noailles', 'Cannes', 'Provence-Alpes-Cote d''Azur'),
('Médiathèque Jean d’Ormesson', 'Cagnes-sur-Mer', 'Provence-Alpes-Cote d''Azur');

-- ABONNES
INSERT INTO ABONNE (nom, prenom, penalise, id_bibliotheque) VALUES
('Bernard', 'Thomas', FALSE, 3),
('Lefevre', 'Camille', FALSE, 1),
('Moreau', 'Julien', FALSE, 2),
('Petit', 'Claire', FALSE, 4),
('Roux', 'Antoine', TRUE, 5),
('Fournier', 'Laura', FALSE, 3),
('Girard', 'Paul', FALSE, 2),
('Andre', 'Manon', FALSE, 1),
('Mercier', 'Hugo', FALSE, 5),
('Dupuis', 'Elise', FALSE, 4),
('Blanc', 'Nicolas', TRUE, 3),
('Garnier', 'Sophie', FALSE, 1),
('Chevalier', 'Maxime', FALSE, 2),
('Perrin', 'Julie', FALSE, 4),
('Lambert', 'Alexandre', FALSE, 5);

-- INSCRIRE
INSERT INTO INSCRIRE (date_inscription, id_abonne, id_bibliotheque) VALUES
('2026-01-18', 1, 3),
('2026-01-22', 2, 1),
('2026-01-25', 3, 2),
('2026-01-28', 4, 4),
('2026-02-01', 5, 5),
('2026-02-03', 6, 3),
('2026-02-06', 7, 2),
('2026-02-08', 8, 1),
('2026-02-10', 9, 5),
('2026-02-12', 10, 4),
('2026-02-15', 11, 3),
('2026-02-18', 12, 1),
('2026-02-20', 13, 2),
('2026-02-22', 14, 4),
('2026-02-25', 15, 5);

-- COLLECTION
INSERT INTO COLLECTION (nom, description) VALUES
('Littérature française', 'Romans et nouvelles d’auteurs français classiques et contemporains'),
('Littérature étrangère', 'Œuvres traduites d’auteurs internationaux'),
('Jeunesse', 'Albums, romans et documentaires pour enfants et adolescents'),
('Bandes dessinées', 'BD franco-belges, comics et mangas'),
('Arts et culture', 'Beaux-arts, cinéma, musique, photographie et architecture'),
('Histoire', 'Histoire locale, nationale et mondiale'),
('Sciences humaines', 'Sociologie, psychologie, philosophie et anthropologie'),
('Sciences et techniques', 'Sciences générales et vulgarisation scientifique'),
('Vie pratique', 'Cuisine, bien-être, santé, jardinage'),
('Langues et apprentissage', 'Méthodes de langues et dictionnaires');

-- OUVRAGES
INSERT INTO OUVRAGE (ISBN, titre, auteur, date_parution, id_collection) VALUES
('9782070360024', 'L’Étranger', 'Albert Camus', '1957-01-01', 1),
('9782253004226', 'Madame Bovary', 'Gustave Flaubert', '1857-04-01', 1),
('9782070413119', '1984', 'George Orwell', '1949-06-08', 2),
('9782211221283', 'Harry Potter à l’école des sorciers', 'J.K. Rowling', '1997-06-26', 3),
('9782205077769', 'Astérix le Gaulois', 'Goscinny & Uderzo', '1961-10-29', 4),
('9783836576019', 'Histoire de l’art', 'Ernst Gombrich', '1950-01-01', 5),
('9782070408504', 'Histoire de France', 'Jacques Bainville', '1924-01-01', 6),
('9782130809810', 'Introduction à la sociologie', 'Pierre Bourdieu', '1980-01-01', 7),
('9782036018442', 'Le grand livre du jardinage', 'Jean-Michel Groult', '2015-03-10', 9),
('9782090380755', 'L’anglais pour tous', 'Harrap’s', '2018-08-22', 10);

-- EXEMPLAIRES (tous disponibles)
INSERT INTO EXEMPLAIRE (etat, salle, rayon, etagere, id_bibliotheque, ISBN) VALUES
('disponible', 'Salle Adultes', 'R1', 'E1', 1, '9782070360024'),
('disponible', 'Salle Adultes', 'R1', 'E2', 3, '9782253004226'),
('disponible', 'Salle Adultes', 'R2', 'E1', 2, '9782070413119'),
('disponible', 'Salle Jeunesse', 'R1', 'E3', 4, '9782211221283'),
('disponible', 'Salle BD', 'R3', 'E4', 5, '9782205077769'),
('disponible', 'Salle Arts', 'R2', 'E2', 3, '9783836576019'),
('disponible', 'Salle Histoire', 'R1', 'E1', 1, '9782070408504'),
('disponible', 'Salle Sciences', 'R2', 'E3', 2, '9782130809810'),
('disponible', 'Salle Pratique', 'R3', 'E1', 4, '9782036018442'),
('disponible', 'Salle Langues', 'R4', 'E2', 5, '9782090380755');

-- EVENEMENTS
INSERT INTO EVENEMENT (type, capacite, id_bibliotheque) VALUES
('Conférence littérature contemporaine', 80, 3),
('Atelier écriture créative', 25, 1),
('Projection documentaire historique', 60, 2),
('Atelier jeunesse lecture', 30, 4),
('Rencontre auteur', 50, 5);

-- PARTICIPER
INSERT INTO PARTICIPER (date_participation, id_abonne, id_evenement) VALUES
('2026-03-05', 1, 1),
('2026-03-05', 6, 1),
('2026-03-07', 3, 2),
('2026-03-07', 9, 2),
('2026-03-10', 4, 3),
('2026-03-10', 10, 3),
('2026-03-12', 7, 4),
('2026-03-12', 14, 4),
('2026-03-15', 2, 5),
('2026-03-15', 15, 5);

-- EMPRUNTER (retournés pour tests)
INSERT INTO EMPRUNTER (date_debut, date_retour_prevue, date_retour_effective, id_abonne, id_exemplaire) VALUES
('2026-02-03', '2026-02-17', '2026-02-17', 2, 3),
('2026-02-05', '2026-02-19', '2026-02-21', 3, 2),
('2026-02-08', '2026-02-22', '2026-02-22', 6, 4),
('2026-02-01', '2026-02-15', '2026-02-15', 1, 1),
('2026-02-10', '2026-02-24', '2026-02-24', 8, 5),
('2026-02-12', '2026-02-26', '2026-02-26', 11, 6),
('2026-02-14', '2026-02-28', '2026-03-01', 15, 7);

-- RESERVER (ajout d'une réservation active pour abonné 2)
INSERT INTO RESERVER (date_reservation, statut, id_abonne, ISBN) VALUES
('2026-02-01', 'En attente', 4, '9782070413119'),
('2026-02-02', 'Confirmée', 7, '9782070360024'),
('2026-02-04', 'Annulée', 9, '9782211221283'),
('2026-02-06', 'Confirmée', 12, '9782205077769'),
('2026-02-08', 'En attente', 15, '9782036018442'),
('2026-01-30', 'active', 2, '9782090380755');

-- TRANSFERER (tous terminés)
INSERT INTO TRANSFERER (date_depart, date_arrivee, id_bibliotheque_depart, id_bibliotheque_arrivee, id_exemplaire) VALUES
('2026-01-20', '2026-01-22', 1, 3, 1),
('2026-01-25', '2026-01-27', 2, 5, 3),
('2026-02-01', '2026-02-03', 4, 1, 4),
('2026-02-05', '2026-02-07', 5, 2, 5),
('2026-02-10', '2026-02-12', 3, 5, 1),
('2026-01-23', '2026-01-25', 1, 3, 2),
('2026-01-24', '2026-01-26', 1, 3, 4),
('2026-01-26', '2026-01-28', 1, 3, 7),
('2026-01-28', '2026-02-01', 2, 5, 2),
('2026-01-30', '2026-02-03', 2, 5, 4),
('2026-02-02', '2026-02-10', 3, 5, 3),
('2026-02-04', '2026-02-09', 3, 5, 5),
('2026-02-08', '2026-02-15', 4, 3, 6),
('2026-02-06', '2026-02-08', 5, 1, 2),
('2026-02-05', '2026-02-09', 4, 2, 1);