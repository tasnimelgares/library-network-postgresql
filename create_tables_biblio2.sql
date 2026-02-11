-- ======================================
-- BIBLIOTHEQUE
-- ======================================
CREATE TABLE BIBLIOTHEQUE (
    id_bibliotheque SERIAL PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    ville VARCHAR(100),
    region VARCHAR(100)
);

-- ======================================
-- ABONNE
-- ======================================
CREATE TABLE ABONNE (
    id_abonne SERIAL PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    prenom VARCHAR(100) NOT NULL,
    penalise BOOLEAN DEFAULT FALSE,
    id_bibliotheque INTEGER REFERENCES BIBLIOTHEQUE(id_bibliotheque)
);

-- ======================================
-- INSCRIRE
-- ======================================
CREATE TABLE INSCRIRE (
    id_inscription SERIAL PRIMARY KEY,
    date_inscription DATE NOT NULL,
    id_abonne INTEGER NOT NULL REFERENCES ABONNE(id_abonne),
    id_bibliotheque INTEGER NOT NULL REFERENCES BIBLIOTHEQUE(id_bibliotheque)
);

-- ======================================
-- COLLECTION
-- ======================================
CREATE TABLE COLLECTION (
    id_collection SERIAL PRIMARY KEY,
    nom VARCHAR(100) NOT NULL,
    description VARCHAR(255)
);

-- ======================================
-- OUVRAGE
-- ======================================
CREATE TABLE OUVRAGE (
    ISBN VARCHAR(13) PRIMARY KEY,
    titre VARCHAR(200) NOT NULL,
    auteur VARCHAR(150),
    date_parution DATE,
    id_collection INTEGER REFERENCES COLLECTION(id_collection)
);

-- ======================================
-- EXEMPLAIRE
-- ======================================
CREATE TABLE EXEMPLAIRE (
    id_exemplaire SERIAL PRIMARY KEY,
    etat VARCHAR(50),
    salle VARCHAR(50),
    rayon VARCHAR(50),
    etagere VARCHAR(50),
    id_bibliotheque INTEGER REFERENCES BIBLIOTHEQUE(id_bibliotheque),
    ISBN VARCHAR(13) REFERENCES OUVRAGE(ISBN)
);

-- ======================================
-- EMPRUNTER
-- ======================================
CREATE TABLE EMPRUNTER (
    id_emprunt SERIAL PRIMARY KEY,
	date_debut DATE NOT NULL,
    date_retour_prevue DATE NOT NULL,
    date_retour_effective DATE,
    id_abonne INTEGER NOT NULL REFERENCES ABONNE(id_abonne),
    id_exemplaire INTEGER NOT NULL REFERENCES EXEMPLAIRE(id_exemplaire)
);

-- ======================================
-- RESERVER
-- ======================================
CREATE TABLE RESERVER (
    id_reservation SERIAL PRIMARY KEY,
	date_reservation DATE NOT NULL,
    statut VARCHAR(30),
    id_abonne INTEGER NOT NULL REFERENCES ABONNE(id_abonne),
    ISBN VARCHAR(13) NOT NULL REFERENCES OUVRAGE(ISBN),
    UNIQUE (id_abonne, ISBN, date_reservation)
);

-- ======================================
-- EVENEMENT
-- ======================================
CREATE TABLE EVENEMENT (
    id_evenement SERIAL PRIMARY KEY,
    type VARCHAR(50),
    capacite INTEGER,
	id_bibliotheque INTEGER NOT NULL REFERENCES BIBLIOTHEQUE(id_bibliotheque)
);

-- ======================================
-- PARTICIPER
-- ======================================
CREATE TABLE PARTICIPER (
    id_participation SERIAL PRIMARY KEY,
	date_participation DATE NOT NULL,
    id_abonne INTEGER NOT NULL REFERENCES ABONNE(id_abonne),
    id_evenement INTEGER NOT NULL REFERENCES EVENEMENT(id_evenement),
    UNIQUE (id_abonne, id_evenement, date_participation)
);

-- ======================================
-- TRANSFERER
-- ======================================
CREATE TABLE TRANSFERER (
    id_transfert SERIAL PRIMARY KEY,
	date_depart DATE,
    date_arrivee DATE,
    id_bibliotheque_depart INTEGER NOT NULL REFERENCES BIBLIOTHEQUE(id_bibliotheque),
    id_bibliotheque_arrivee INTEGER NOT NULL REFERENCES BIBLIOTHEQUE(id_bibliotheque),
	id_exemplaire INTEGER NOT NULL REFERENCES EXEMPLAIRE(id_exemplaire)
);