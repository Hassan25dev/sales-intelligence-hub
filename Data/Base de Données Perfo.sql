/*
 * SCRIPT DDL - CREATION DU DATA WAREHOUSE (SCHEMA FLOCON / 3NF)
 * SGBD : SQL Server
  */
 Drop database Perfo
 go
 create database Perfo
 go
 Use Perfo
 go
-- 1. Création des Dimensions de niveau supérieur (sans dépendances FK)
-- =================================================================

CREATE TABLE dbo.Dim_Categorie (
    ID_Categorie INT IDENTITY(1,1) NOT NULL,
    Libelle_Categorie NVARCHAR(50) NOT NULL,
    CONSTRAINT PK_Dim_Categorie PRIMARY KEY CLUSTERED (ID_Categorie)
);

CREATE TABLE dbo.Dim_Vendeur (
    ID_Vendeur INT IDENTITY(1,1) NOT NULL,
    Nom NVARCHAR(50) NOT NULL,
    Prenom NVARCHAR(50) NOT NULL,
    URL_Photo NVARCHAR(255) NULL,
    CONSTRAINT PK_Dim_Vendeur PRIMARY KEY CLUSTERED (ID_Vendeur)
);

CREATE TABLE dbo.Dim_Client (
    ID_Client INT IDENTITY(1,1) NOT NULL,
    Civilite NVARCHAR(10) NULL, -- M., Mme, Mlle
    Nom_Complet NVARCHAR(100) NOT NULL,
    Ville NVARCHAR(50) NULL,
    CONSTRAINT PK_Dim_Client PRIMARY KEY CLUSTERED (ID_Client)
);

CREATE TABLE dbo.Dim_Temps (
    Date_Key DATE NOT NULL,
    Annee INT NOT NULL,
    Trimestre INT NOT NULL,
    Mois_Num INT NOT NULL,
    Mois_Nom NVARCHAR(15) NOT NULL,
    Semaine_Num INT NOT NULL,
    Jour_Semaine NVARCHAR(15) NOT NULL,
    CONSTRAINT PK_Dim_Temps PRIMARY KEY CLUSTERED (Date_Key)
);

-- 2. Création des Dimensions dépendantes (Hiérarchie Produit - Flocon)
-- ====================================================================

CREATE TABLE dbo.Dim_Sous_Categorie (
    ID_Sous_Categorie INT IDENTITY(1,1) NOT NULL,
    Libelle_Sous_Cat NVARCHAR(50) NOT NULL,
    ID_Categorie INT NOT NULL, -- FK vers Dim_Categorie
    CONSTRAINT PK_Dim_Sous_Categorie PRIMARY KEY CLUSTERED (ID_Sous_Categorie)
);

CREATE TABLE dbo.Dim_Produit (
    ID_Produit INT IDENTITY(1,1) NOT NULL,
    Nom_Produit NVARCHAR(100) NOT NULL,
    Cout_Unitaire_Std DECIMAL(18,2) NOT NULL DEFAULT 0,
    Prix_Unitaire_Std DECIMAL(18,2) NOT NULL DEFAULT 0,
    ID_Sous_Categorie INT NOT NULL, -- FK vers Dim_Sous_Categorie
    CONSTRAINT PK_Dim_Produit PRIMARY KEY CLUSTERED (ID_Produit)
);

-- 3. Création des Tables de Faits
-- ===============================

-- Table de Faits : Budget (Granularité : Mensuelle par Catégorie)
CREATE TABLE dbo.Fait_Budget (
    ID_Budget INT IDENTITY(1,1) NOT NULL,
    Date_Debut_Mois DATE NOT NULL, -- FK vers Dim_Temps
    ID_Categorie INT NOT NULL,     -- FK vers Dim_Categorie
    Montant_Objectif DECIMAL(18,2) NOT NULL,
    CONSTRAINT PK_Fait_Budget PRIMARY KEY CLUSTERED (ID_Budget)
);

-- Table de Faits : Ventes (Granularité : Transactionnelle)
CREATE TABLE dbo.Fait_Ventes (
    ID_Vente BIGINT IDENTITY(1,1) NOT NULL,
    Date_Key DATE NOT NULL,        -- FK vers Dim_Temps
    ID_Produit INT NOT NULL,       -- FK vers Dim_Produit
    ID_Vendeur INT NOT NULL,       -- FK vers Dim_Vendeur
    ID_Client INT NOT NULL,        -- FK vers Dim_Client
    Quantite INT NOT NULL,
    Montant_Vente DECIMAL(18,2) NOT NULL, -- CA Réel
    Cout_Total DECIMAL(18,2) NOT NULL,    -- Coût Réel
    CONSTRAINT PK_Fait_Ventes PRIMARY KEY CLUSTERED (ID_Vente)
);

-- 4. Ajout des Contraintes de Clés Étrangères (Foreign Keys)
-- ==========================================================

-- FK pour la hiérarchie Produit (3NF)
ALTER TABLE dbo.Dim_Sous_Categorie WITH CHECK ADD CONSTRAINT FK_Dim_Sous_Categorie_Dim_Categorie 
FOREIGN KEY(ID_Categorie) REFERENCES dbo.Dim_Categorie (ID_Categorie);

ALTER TABLE dbo.Dim_Produit WITH CHECK ADD CONSTRAINT FK_Dim_Produit_Dim_Sous_Categorie 
FOREIGN KEY(ID_Sous_Categorie) REFERENCES dbo.Dim_Sous_Categorie (ID_Sous_Categorie);

-- FK pour Fait_Budget
ALTER TABLE dbo.Fait_Budget WITH CHECK ADD CONSTRAINT FK_Fait_Budget_Dim_Temps 
FOREIGN KEY(Date_Debut_Mois) REFERENCES dbo.Dim_Temps (Date_Key);

ALTER TABLE dbo.Fait_Budget WITH CHECK ADD CONSTRAINT FK_Fait_Budget_Dim_Categorie 
FOREIGN KEY(ID_Categorie) REFERENCES dbo.Dim_Categorie (ID_Categorie);

-- FK pour Fait_Ventes
ALTER TABLE dbo.Fait_Ventes WITH CHECK ADD CONSTRAINT FK_Fait_Ventes_Dim_Temps 
FOREIGN KEY(Date_Key) REFERENCES dbo.Dim_Temps (Date_Key);

ALTER TABLE dbo.Fait_Ventes WITH CHECK ADD CONSTRAINT FK_Fait_Ventes_Dim_Produit 
FOREIGN KEY(ID_Produit) REFERENCES dbo.Dim_Produit (ID_Produit);

ALTER TABLE dbo.Fait_Ventes WITH CHECK ADD CONSTRAINT FK_Fait_Ventes_Dim_Vendeur 
FOREIGN KEY(ID_Vendeur) REFERENCES dbo.Dim_Vendeur (ID_Vendeur);

ALTER TABLE dbo.Fait_Ventes WITH CHECK ADD CONSTRAINT FK_Fait_Ventes_Dim_Client 
FOREIGN KEY(ID_Client) REFERENCES dbo.Dim_Client (ID_Client);

---Alimentation:
-- Configuration de la langue pour avoir les mois en Français
SET LANGUAGE French;
GO

DECLARE @StartDate DATE = '2023-01-01';
DECLARE @EndDate DATE = '2026-12-31';

WITH DateSequence AS (
    SELECT @StartDate AS Date_Key
    UNION ALL
    SELECT DATEADD(DAY, 1, Date_Key)
    FROM DateSequence
    WHERE Date_Key < @EndDate
)
INSERT INTO dbo.Dim_Temps (Date_Key, Annee, Trimestre, Mois_Num, Mois_Nom, Semaine_Num, Jour_Semaine)
SELECT 
    Date_Key,
    YEAR(Date_Key),
    DATEPART(QUARTER, Date_Key),
    MONTH(Date_Key),
    DATENAME(MONTH, Date_Key),
    DATEPART(WEEK, Date_Key),
    DATENAME(WEEKDAY, Date_Key)
FROM DateSequence
OPTION (MAXRECURSION 0); -- Nécessaire pour dépasser la limite de récursion par défaut
GO

--
-- A. Catégories
INSERT INTO dbo.Dim_Categorie (Libelle_Categorie) VALUES 
('Cuisine'), 
('Informatique'), 
('Jardinage'), 
('Mobilier');

-- B. Sous-Catégories (On assume les ID générés 1, 2, 3, 4 ci-dessus)
INSERT INTO dbo.Dim_Sous_Categorie (Libelle_Sous_Cat, ID_Categorie) VALUES 
-- Cuisine (ID 1)
('Bouilloire', 1), ('Grille-pain', 1), ('Micro-ondes', 1),
-- Informatique (ID 2)
('Laptop', 2), ('Ecran', 2), ('Accessoires', 2),
-- Jardinage (ID 3)
('Outillage', 3), ('Mobilier Jardin', 3),
-- Mobilier (ID 4)
('Tables', 4), ('Chaises', 4), ('Eclairage', 4);

-- C. Produits (Exemples basés sur tes captures)
-- Note: Les prix sont estimatifs pour la cohérence
INSERT INTO dbo.Dim_Produit (Nom_Produit, Cout_Unitaire_Std, Prix_Unitaire_Std, ID_Sous_Categorie) VALUES 
('Lenovo Yoga', 600, 950, 4),        -- Laptop
('MacBook Pro 2021', 1200, 1800, 4), -- Laptop
('Dell XPS', 900, 1400, 4),          -- Laptop
('HP ProBook', 500, 800, 4),         -- Laptop
('Table à deux chaises', 80, 150, 9),-- Tables
('Table extérieure carrée', 60, 120, 8), -- Mobilier Jardin
('Inclinable moderne', 200, 450, 10),-- Chaises
('Lampes LED', 10, 25, 11),          -- Eclairage
('Grille-pain 2 fentes', 15, 40, 2), -- Grille-pain
('Bouilloire en acier', 20, 45, 1);  -- Bouilloire

-- D. Vendeurs (Noms du Dashboard)
INSERT INTO dbo.Dim_Vendeur (Nom, Prenom, URL_Photo) VALUES 
('KHAIR', 'Ayoub', 'url_ayoub.jpg'),
('OMARI', 'Saad', 'url_saad.jpg'),
('CHARQUI', 'Sara', 'url_sara.jpg'),
('ALAOUI', 'Houda', 'url_houda.jpg'),
('BADR', 'Arije', 'url_arije.jpg'),
('FARISSY', 'Chahde', 'url_chahde.jpg'),
('AGOUMI', 'Adam', 'url_adam.jpg'),
('AGOUMI', 'Amine', 'url_amine.jpg');

-- E. Clients (Top 5 du Dashboard + autres)
INSERT INTO dbo.Dim_Client (Civilite, Nom_Complet, Ville) VALUES 
('Mlle.', 'Arij CHAABI', 'Casablanca'),
('M.', 'Amine HAFIDI', 'Rabat'),
('M.', 'Ahmed BENCHEMSI', 'Marrakech'),
('M.', 'Mohamed ELBRINI', 'Tanger'),
('M.', 'Khalid MODAFFAR', 'Fès'),
('Mme', 'Salma BENNANI', 'Agadir');


---Table de Fait
DECLARE @i INT = 0;
DECLARE @MaxRows INT = 5000; -- Nombre de transactions à générer

-- Variables pour les valeurs aléatoires
DECLARE @RandDate DATE;
DECLARE @RandProduct INT;
DECLARE @RandVendeur INT;
DECLARE @RandClient INT;
DECLARE @RandQty INT;
DECLARE @Price DECIMAL(18,2);
DECLARE @Cost DECIMAL(18,2);

WHILE @i < @MaxRows
BEGIN
    -- 1. Générer une date aléatoire entre 2024 et 2025
    SET @RandDate = DATEADD(DAY, ABS(CHECKSUM(NEWID())) % 730, '2024-01-01');

    -- 2. Sélectionner aléatoirement des clés étrangères valides
    SELECT TOP 1 @RandProduct = ID_Produit, @Price = Prix_Unitaire_Std, @Cost = Cout_Unitaire_Std 
    FROM dbo.Dim_Produit ORDER BY NEWID();

    SELECT TOP 1 @RandVendeur = ID_Vendeur FROM dbo.Dim_Vendeur ORDER BY NEWID();
    SELECT TOP 1 @RandClient = ID_Client FROM dbo.Dim_Client ORDER BY NEWID();

    -- 3. Générer quantité (entre 1 et 20)
    SET @RandQty = ABS(CHECKSUM(NEWID())) % 20 + 1;

    -- *ASTUCE EXPERT* : Simuler la chute du mois d'Août (vue sur ton graph)
    -- Si on est en Août, on divise la quantité par 5 pour simuler la baisse
    IF MONTH(@RandDate) = 8 
       SET @RandQty = CASE WHEN @RandQty > 5 THEN @RandQty / 5 ELSE 1 END;

    -- 4. Insertion dans la table de faits
    INSERT INTO dbo.Fait_Ventes (Date_Key, ID_Produit, ID_Vendeur, ID_Client, Quantite, Montant_Vente, Cout_Total)
    VALUES (
        @RandDate,
        @RandProduct,
        @RandVendeur,
        @RandClient,
        @RandQty,
        @Price * @RandQty,       -- CA = Prix * Qty
        @Cost * @RandQty         -- Coût = Coût * Qty
    );

    SET @i = @i + 1;
END;
GO

---budget
INSERT INTO dbo.Fait_Budget (Date_Debut_Mois, ID_Categorie, Montant_Objectif)
SELECT 
    DATEFROMPARTS(Annee, Mois_Num, 1),
    C.ID_Categorie,
    150000 -- Objectif mensuel fixe arbitraire
FROM dbo.Dim_Temps T
CROSS JOIN dbo.Dim_Categorie C
WHERE T.Jour_Semaine = 'Lundi' -- Juste pour limiter, on prend 1 ligne par mois via Group By en réalité
  AND T.Annee IN (2024, 2025)
GROUP BY Annee, Mois_Num, C.ID_Categorie;


----budget
INSERT INTO dbo.Fait_Budget (Date_Debut_Mois, ID_Categorie, Montant_Objectif)
SELECT 
    DATEFROMPARTS(Annee, Mois_Num, 1),
    C.ID_Categorie,
    140000 -- Objectif mensuel fixe arbitraire
FROM dbo.Dim_Temps T
CROSS JOIN dbo.Dim_Categorie C
WHERE T.Jour_Semaine = 'SAMEDI' -- Juste pour limiter, on prend 1 ligne par mois via Group By en réalité
  AND T.Annee IN (2024, 2025)
GROUP BY Annee, Mois_Num, C.ID_Categorie;

--
