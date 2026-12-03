-- =============================================================================
-- 03_insertion.sql — Jeu de données cohérent (Nancy, Grenoble, Paris)
-- Respecte intégralement : historisation des grades, date prévisionnelle ATER,
-- 5 mandats complets (24 titulaires + bureau), 3 réunions chronologiques par poste,
-- exactement 2 rapports par dossier évalué, présélection explicite, affectation
-- successive après refus, 2018 + 2022-2026 et les 7 requêtes obligatoires.
-- =============================================================================

SET search_path TO cse, public;

-- 1. Universités et organismes
INSERT INTO universite (id_universite, nom_universite, ville) VALUES
(1, 'Université de Lorraine',     'Nancy'),
(2, 'Université Grenoble Alpes',  'Grenoble'),
(3, 'Sorbonne Université',        'Paris'),
(4, 'Université de Strasbourg',   'Strasbourg'),
(5, 'CNRS',                       'Paris');

-- 2. Disciplines (sections CNU)
INSERT INTO discipline (num_section_cnu, intitule_discipline) VALUES
(27, 'Informatique'),
(25, 'Mathématiques');

-- 3. Personnes (identité unique ; le grade est historisé dans `historique_grade`)
INSERT INTO personne (id_personne, nom, prenom, email, id_universite) VALUES
-- 1..12 : Collège PR/DR Nancy (10 PR + 2 DR)
(1,  'Smaili',     'Kamel',     'k.smaili@univ-lorraine.fr',     1),
(2,  'Laggoun',    'Amine',     'a.laggoun@univ-lorraine.fr',    1),
(3,  'Lefort',     'Hélène',    'h.lefort@univ-lorraine.fr',     1),
(4,  'Mercier',    'Philippe',  'p.mercier@univ-lorraine.fr',    1),
(5,  'Rousseau',   'Catherine', 'c.rousseau@univ-grenoble.fr',   2),
(6,  'Girard',     'Alain',     'a.girard@unistra.fr',           4),
(7,  'Fontaine',   'Isabelle',  'i.fontaine@sorbonne.fr',        3),
(8,  'Chevalier',  'Bruno',     'b.chevalier@univ-lorraine.fr',  1),
(9,  'Perrin',     'Valérie',   'v.perrin@unistra.fr',           4),
(10, 'Robin',      'Didier',    'd.robin@univ-lorraine.fr',      1),
(11, 'Marchand',   'Olivier',   'o.marchand@cnrs.fr',            5),
(12, 'Gauthier',   'Céline',    'c.gauthier@cnrs.fr',            5),
-- 13..24 : Collège MC/CR Nancy (10 MC + 2 CR ; 13 = cumul membre + candidate PR)
(13, 'Martin',     'Claire',    'c.martin@univ-lorraine.fr',     1),
(14, 'Bernard',    'Thomas',    't.bernard@univ-grenoble.fr',    2),
(15, 'Dubois',     'Julie',     'j.dubois@univ-lorraine.fr',     1),
(16, 'Robert',     'Nicolas',   'n.robert@univ-lorraine.fr',     1),
(17, 'Richard',    'Aurélie',   'a.richard@univ-lorraine.fr',    1),
(18, 'Durand',     'Sébastien', 's.durand@univ-lorraine.fr',     1),
(19, 'Simon',      'Mélanie',   'm.simon@unistra.fr',            4),
(20, 'Michel',     'François',  'f.michel@sorbonne.fr',          3),
(21, 'Lefebvre',   'Caroline',  'c.lefebvre@univ-lorraine.fr',   1),
(22, 'Leroy',      'Antoine',   'a.leroy@unistra.fr',            4),
(23, 'Roux-CNRS',  'Damien',    'd.roux@cnrs.fr',                5),
(24, 'Blanc',      'Sandrine',  's.blanc@cnrs.fr',               5),
-- 25..28 : Suppléants Nancy
(25, 'Vidal',      'Marc',      'm.vidal@univ-lorraine.fr',      1),
(26, 'Noel',       'Stéphanie', 's.noel@cnrs.fr',                5),
(27, 'Colin',      'Romain',    'r.colin@univ-lorraine.fr',      1),
(28, 'Arnaud',     'Laure',     'l.arnaud@cnrs.fr',              5),
-- 29..38 : Complément PR/DR Grenoble
(29, 'Faure',      'Jean-Luc',  'jl.faure@univ-grenoble.fr',     2),
(30, 'Andre',      'Nathalie',  'n.andre@univ-grenoble.fr',      2),
(31, 'Lambert',    'Christophe','c.lambert@univ-grenoble.fr',    2),
(32, 'Bonnet',     'Sylvie',    's.bonnet@univ-grenoble.fr',     2),
(33, 'Francois',   'Éric',      'e.francois@sorbonne.fr',        3),
(34, 'Martinez',   'Patricia',  'p.martinez@unistra.fr',         4),
(35, 'Legrand',    'Gilles',    'g.legrand@univ-grenoble.fr',    2),
(36, 'Lemaire',    'Anne',      'a.lemaire@univ-grenoble.fr',    2),
(37, 'Meyer',      'Laurent',   'l.meyer@cnrs.fr',               5),
(38, 'Dumas',      'Béatrice',  'b.dumas@cnrs.fr',               5),
-- 39..48 : Complément MC/CR Grenoble
(39, 'Henry',      'Benoît',    'b.henry@univ-grenoble.fr',      2),
(40, 'Renaud',     'Pauline',   'p.renaud@univ-grenoble.fr',     2),
(41, 'Nicolas',    'Julien',    'j.nicolas@univ-grenoble.fr',    2),
(42, 'Lacroix',    'Camille',   'c.lacroix@univ-grenoble.fr',    2),
(43, 'Fabre',      'Guillaume', 'g.fabre@sorbonne.fr',           3),
(44, 'Aubert',     'Claire-L',  'cl.aubert@unistra.fr',          4),
(45, 'Picard',     'Mathieu',   'm.picard@univ-grenoble.fr',     2),
(46, 'Roger',      'Delphine',  'd.roger@univ-grenoble.fr',      2),
(47, 'Roche',      'Vincent',   'v.roche@cnrs.fr',               5),
(48, 'Roy',        'Marion',    'm.roy@cnrs.fr',                 5),
-- 49..50 : Suppléants Grenoble
(49, 'Barbier',    'Olivier',   'o.barbier@univ-grenoble.fr',    2),
(50, 'Brun',       'Cécile',    'c.brun@univ-grenoble.fr',       2),
-- 51..59 : Candidats dédiés
(51, 'Dupont',     'Georges',   'g.dupont@unistra.fr',           4),
(52, 'Laurent',    'Sophie',    's.laurent@univ-grenoble.fr',    2),
(53, 'Benali',     'Karim',     'k.benali@univ-lorraine.fr',     1),
(54, 'Moreau',     'Lucas',     'l.moreau@univ-lorraine.fr',     1),
(55, 'Petit',      'Nadia',     'n.petit@unistra.fr',            4),
(56, 'Lefevre',    'Hugo',      'h.lefevre@sorbonne.fr',         3),
(57, 'Roux',       'Amélie',    'a.roux@unistra.fr',             4),
(58, 'Idrissi',    'Youssef',   'y.idrissi@univ-lorraine.fr',    1),
(59, 'Garnier',    'Élodie',    'e.garnier@univ-grenoble.fr',    2);

-- 4. HistoriqueGrade (historisation complète des grades, sans redondance)
INSERT INTO historique_grade (id_personne, corps, date_debut_grade, date_fin_grade) VALUES
-- PR/DR permanents depuis 2010
(1,'PR','2010-09-01',NULL),(2,'PR','2010-09-01',NULL),(3,'PR','2010-09-01',NULL),(4,'PR','2010-09-01',NULL),
(5,'PR','2010-09-01',NULL),(6,'PR','2010-09-01',NULL),(7,'PR','2010-09-01',NULL),(8,'PR','2010-09-01',NULL),
(9,'PR','2010-09-01',NULL),(10,'PR','2010-09-01',NULL),(11,'DR','2010-09-01',NULL),(12,'DR','2010-09-01',NULL),
-- MC/CR permanents depuis 2012
(13,'MC','2013-09-01',NULL),(14,'MC','2012-09-01',NULL),(15,'MC','2012-09-01',NULL),(16,'MC','2012-09-01',NULL),
(17,'MC','2012-09-01',NULL),(18,'MC','2012-09-01',NULL),(19,'MC','2012-09-01',NULL),(20,'MC','2012-09-01',NULL),
(21,'MC','2012-09-01',NULL),(22,'MC','2012-09-01',NULL),(23,'CR','2012-09-01',NULL),(24,'CR','2012-09-01',NULL),
-- Suppléants Nancy
(25,'PR','2012-09-01',NULL),(26,'DR','2012-09-01',NULL),(27,'MC','2013-09-01',NULL),(28,'CR','2013-09-01',NULL),
-- Membres Grenoble
(29,'PR','2012-09-01',NULL),(30,'PR','2012-09-01',NULL),(31,'PR','2012-09-01',NULL),(32,'PR','2012-09-01',NULL),
(33,'PR','2012-09-01',NULL),(34,'PR','2012-09-01',NULL),(35,'PR','2012-09-01',NULL),(36,'PR','2012-09-01',NULL),
(37,'DR','2012-09-01',NULL),(38,'DR','2012-09-01',NULL),
(39,'MC','2014-09-01',NULL),(40,'MC','2014-09-01',NULL),(41,'MC','2014-09-01',NULL),(42,'MC','2014-09-01',NULL),
(43,'MC','2014-09-01',NULL),(44,'MC','2014-09-01',NULL),(45,'MC','2014-09-01',NULL),(46,'MC','2014-09-01',NULL),
(47,'CR','2014-09-01',NULL),(48,'CR','2014-09-01',NULL),
(49,'PR','2015-09-01',NULL),(50,'MC','2015-09-01',NULL),
-- Candidats avec évolutions de grade historisées !
(51,'MC','2012-09-01',NULL),                                     -- Georges Dupont : MC
(52,'MC','2014-09-01',NULL),                                     -- Sophie Laurent : MC
(53,'MC','2015-09-01',NULL),                                     -- Karim Benali   : MC
(54,'Doctorant','2023-09-01',NULL),                              -- Lucas Moreau   : Doctorant (ATER 2026)
(55,'ATER','2024-09-01',NULL),                                   -- Nadia Petit    : ATER
(56,'ATER','2024-09-01',NULL),                                   -- Hugo Lefevre   : ATER
(57,'MC','2010-09-01','2024-08-31'),                             -- Amélie Roux    : MC de 2010 à 2024
(57,'PR','2024-09-01',NULL),                                     -- Amélie Roux    : promue PR suite à NCY-2024-PR-01 !
(58,'ATER','2017-09-01','2025-08-31'),                           -- Youssef Idrissi : ATER puis recruté MC en 2025
(58,'MC','2025-09-01',NULL),
(59,'ATER','2022-09-01',NULL);                                   -- Élodie Garnier : ATER

-- 5. Diplômes (avec date_soutenance_prevue renseignée pour Lucas Moreau, candidat ATER)
INSERT INTO diplome (type_diplome, statut_diplome, date_obtention, date_soutenance_prevue, etablissement, id_personne, num_section_cnu) VALUES
('Doctorat', 'Obtenu',  '2012-11-20', NULL,         'Université de Lorraine',    13, 27),
('HDR',      'Obtenu',  '2023-06-15', NULL,         'Université de Lorraine',    13, 27),
('Doctorat', 'Obtenu',  '2011-12-05', NULL,         'Université de Strasbourg',  51, 27),
('HDR',      'Obtenu',  '2021-11-10', NULL,         'Université de Strasbourg',  51, 27),
('Doctorat', 'Obtenu',  '2013-09-18', NULL,         'Université Grenoble Alpes', 52, 27),
('HDR',      'Obtenu',  '2024-01-22', NULL,         'Université Grenoble Alpes', 52, 27),
('Doctorat', 'Obtenu',  '2014-10-12', NULL,         'Université de Lorraine',    53, 27),
('HDR',      'Obtenu',  '2024-11-08', NULL,         'Université de Lorraine',    53, 27),
('Doctorat', 'EnCours', NULL,         '2026-09-15', 'Université de Lorraine',    54, 27), -- Date prévisionnelle ATER !
('Doctorat', 'Obtenu',  '2024-12-10', NULL,         'Université de Strasbourg',  55, 27),
('Doctorat', 'Obtenu',  '2024-11-28', NULL,         'Sorbonne Université',       56, 27),
('Doctorat', 'Obtenu',  '2007-12-01', NULL,         'Université de Strasbourg',  57, 27),
('HDR',      'Obtenu',  '2017-05-15', NULL,         'Université de Strasbourg',  57, 27),
('Doctorat', 'Obtenu',  '2017-10-20', NULL,         'Université de Lorraine',    58, 27),
('Doctorat', 'Obtenu',  '2022-11-14', NULL,         'Université Grenoble Alpes', 59, 27);

-- 6. Qualifications CNU (durée exacte 4 ans)
INSERT INTO qualification (corps_qualifie, date_debut, date_fin, id_personne, num_section_cnu) VALUES
('PR', '2024-02-01', '2028-02-01', 13, 27),
('PR', '2022-02-01', '2026-02-01', 51, 27), -- Georges Dupont (couvre 2022)
('PR', '2023-02-01', '2027-02-01', 51, 27), -- Georges Dupont (couvre 2026)
('PR', '2024-02-01', '2028-02-01', 52, 27),
('PR', '2025-02-01', '2029-02-01', 53, 27),
('MC', '2025-02-01', '2029-02-01', 55, 27),
('MC', '2025-02-01', '2029-02-01', 56, 27),
('PR', '2018-02-01', '2022-02-01', 57, 27),
('PR', '2022-02-01', '2026-02-01', 57, 27),
('MC', '2018-02-01', '2022-02-01', 58, 27),
('MC', '2022-02-01', '2026-02-01', 58, 27),
('MC', '2023-02-01', '2027-02-01', 59, 27);

-- 7. Publications et auteurs (3 publications de M. Georges Dupont en 2018 + 1 en 2021)
INSERT INTO publication (id_publication, titre, type_support, nom_support, annee_parution, est_internationale) VALUES
(1, 'Indexation dynamique par B-arbres en mémoire principale',          'Revue',   'ACM Transactions on Database Systems', 2018, TRUE),
(2, 'Optimisation de requêtes relationnelles sur graphes distribués', 'Congres', 'VLDB International Conference',        2018, TRUE),
(3, 'Contraintes d''intégrité temporelles dans les SGBD relationnels','Revue',   'Information Systems',                  2018, TRUE),
(4, 'Apprentissage automatique pour le choix d''index SQL',           'Congres', 'SIGMOD Conference',                    2021, TRUE),
(5, 'Évaluation de performances des B+-arbres concurrents',           'Revue',   'IEEE TKDE',                            2024, TRUE);

INSERT INTO est_auteur (id_personne, id_publication, ordre_auteur) VALUES
(51, 1, 1), (51, 2, 2), (13, 2, 1), (51, 3, 1), (51, 4, 1), (55, 5, 1);

-- 8. Enseignements et charges administratives
INSERT INTO enseignement (intitule_cours, niveau, volume_horaire, annee_univ, etablissement, id_personne) VALUES
('Conception de bases de données', 'L3 MIAGE', 48, '2024-2025', 'Université de Strasbourg', 51),
('Algorithmique avancée',          'M1 Info',  36, '2024-2025', 'Université de Lorraine',   13),
('Systèmes de gestion de BDD',     'L3 Info',  42, '2024-2025', 'Université de Strasbourg', 55);

INSERT INTO charge_administrative (intitule_charge, annee_debut, annee_fin, etablissement, id_personne) VALUES
('Responsable de la Licence 3 MIAGE',     2021, 2025, 'Université de Strasbourg', 51),
('Membre du conseil de département Info', 2022, NULL, 'Université de Lorraine',   13),
('Co-responsable des stages de Master 1', 2023, 2025, 'Université Grenoble Alpes',52);

-- 9. CSE et Mandats (4 ans exacts)
INSERT INTO cse (id_cse, code_cse, date_creation, id_universite, num_section_cnu) VALUES
(1, 'CSE-NANCY-27',    '2010-09-01', 1, 27),
(2, 'CSE-GRENOBLE-27', '2010-09-01', 2, 27),
(3, 'CSE-PARIS-27',    '2010-09-01', 3, 27);

INSERT INTO mandat (id_mandat, date_debut_mandat, date_fin_mandat, id_cse) VALUES
(1, '2016-09-01', '2020-09-01', 1), -- Nancy 2016-2020 (2018)
(2, '2020-09-01', '2024-09-01', 1), -- Nancy 2020-2024 (2022, 2023, 2024)
(3, '2024-09-01', '2028-09-01', 1), -- Nancy 2024-2028 (2025, 2026)
(4, '2024-09-01', '2028-09-01', 2), -- Grenoble 2024-2028
(5, '2024-09-01', '2028-09-01', 3); -- Paris 2024-2028

-- 10. Composition complète des 5 mandats (CHACUN avec 24 titulaires = 12 PR_DR + 12 MC_CR + bureau complet)
-- Mandats 1, 2, 3 de Nancy
INSERT INTO siege (id_mandat, id_personne, statut_membre, college, role_bureau)
SELECT m.id_mandat, p.id_personne, 'Titulaire',
       CASE WHEN p.id_personne <= 12 THEN 'PR_DR' ELSE 'MC_CR' END,
       CASE p.id_personne
            WHEN 1  THEN 'President'
            WHEN 2  THEN 'VicePresident'
            WHEN 15 THEN 'Assesseur'
            ELSE 'Aucun'
       END
FROM mandat m
CROSS JOIN personne p
WHERE m.id_mandat IN (1, 2, 3) AND p.id_personne BETWEEN 1 AND 24;

INSERT INTO siege (id_mandat, id_personne, statut_membre, college, role_bureau)
SELECT m.id_mandat, p.id_personne, 'Suppleant',
       CASE WHEN p.id_personne IN (25, 26) THEN 'PR_DR' ELSE 'MC_CR' END, 'Aucun'
FROM mandat m
CROSS JOIN personne p
WHERE m.id_mandat IN (1, 2, 3) AND p.id_personne BETWEEN 25 AND 28;

-- Mandat 4 de Grenoble : 24 titulaires (membres communs avec Nancy : 1, 5, 14, 18) + 2 suppléants
INSERT INTO siege (id_mandat, id_personne, statut_membre, college, role_bureau)
SELECT 4, p.id_personne, 'Titulaire',
       CASE WHEN fn_corps_a_date(p.id_personne, '2024-09-01') IN ('PR', 'DR') THEN 'PR_DR' ELSE 'MC_CR' END,
       CASE p.id_personne
            WHEN 29 THEN 'President'
            WHEN 30 THEN 'VicePresident'
            WHEN 39 THEN 'Assesseur'
            ELSE 'Aucun'
       END
FROM personne p
WHERE p.id_personne IN (1, 5, 14, 18) OR p.id_personne BETWEEN 29 AND 48;

INSERT INTO siege (id_mandat, id_personne, statut_membre, college, role_bureau) VALUES
(4, 49, 'Suppleant', 'PR_DR', 'Aucun'),
(4, 50, 'Suppleant', 'MC_CR', 'Aucun');

-- Mandat 5 de Paris : 24 titulaires complets (12 PR_DR + 12 MC_CR) + bureau complet (7 PR, 33 PR, 20 MC)
INSERT INTO siege (id_mandat, id_personne, statut_membre, college, role_bureau)
SELECT 5, p.id_personne, 'Titulaire',
       CASE WHEN fn_corps_a_date(p.id_personne, '2024-09-01') IN ('PR', 'DR') THEN 'PR_DR' ELSE 'MC_CR' END,
       CASE p.id_personne
            WHEN 7  THEN 'President'
            WHEN 33 THEN 'VicePresident'
            WHEN 20 THEN 'Assesseur'
            ELSE 'Aucun'
       END
FROM personne p
WHERE p.id_personne IN (
    -- 12 PR/DR
    7, 33, 6, 9, 11, 12, 34, 37, 38, 3, 4, 8,
    -- 12 MC/CR
    20, 43, 19, 22, 23, 24, 44, 47, 48, 16, 17, 21
);

-- 11. Couples Titulaire / Suppléant (Supplee)
INSERT INTO supplee (id_mandat, id_titulaire, id_suppleant) VALUES
(3, 3,  25), (3, 11, 26), (3, 16, 27), (3, 23, 28),
(4, 29, 49), (4, 39, 50);

-- 12. Postes ouverts (tous validés par fn_verifier_mandat_complet !)
INSERT INTO poste (id_poste, reference_poste, type_poste, annee_recrutement, profil_poste, id_mandat) VALUES
(1,  'NCY-2018-PR-01',   'PR',   2018, 'Bases de données et systèmes distribués', 1),
(2,  'NCY-2018-MC-02',   'MC',   2018, 'Algorithmique et science des données',    1),
(3,  'NCY-2022-PR-01',   'PR',   2022, 'Systèmes d''information et IA',           2),
(4,  'NCY-2023-MC-01',   'MC',   2023, 'Ingénierie des données',                  2),
(5,  'NCY-2024-PR-01',   'PR',   2024, 'Bases de données massives',               2),
(6,  'NCY-2025-MC-01',   'MC',   2025, 'Réseaux et bases de données',             3),
(7,  'NCY-2026-PR-01',   'PR',   2026, 'Systèmes de gestion de bases de données', 3),
(8,  'NCY-2026-MC-02',   'MC',   2026, 'Conception de systèmes d''information',   3),
(9,  'NCY-2026-ATER-03', 'ATER', 2026, 'Informatique générale L3 MIAGE',          3),
(10, 'PAR-2026-PR-01',   'PR',   2026, 'Bases de données avancées',               5);

-- 13. Réunions (3 réunions chronologiques Preselection < Audition < SelectionClassement pour chaque session)
INSERT INTO reunion (id_reunion, type_reunion, date_reunion, annee_session, lieu, id_mandat) VALUES
-- 2018 (Mandat 1)
(1,  'Preselection',        '2018-04-10', 2018, 'Nancy - Campus Sciences', 1),
(2,  'Audition',            '2018-05-12', 2018, 'Nancy - Campus Sciences', 1),
(3,  'SelectionClassement', '2018-05-20', 2018, 'Nancy - Campus Sciences', 1),
-- 2022 (Mandat 2)
(4,  'Preselection',        '2022-04-08', 2022, 'Nancy - Campus Sciences', 2),
(5,  'Audition',            '2022-05-10', 2022, 'Nancy - Campus Sciences', 2),
(6,  'SelectionClassement', '2022-05-18', 2022, 'Nancy - Campus Sciences', 2),
-- 2023 (Mandat 2)
(7,  'Preselection',        '2023-04-07', 2023, 'Nancy - Campus Sciences', 2),
(8,  'Audition',            '2023-05-11', 2023, 'Nancy - Campus Sciences', 2),
(9,  'SelectionClassement', '2023-05-19', 2023, 'Nancy - Campus Sciences', 2),
-- 2024 (Mandat 2)
(10, 'Preselection',        '2024-04-09', 2024, 'Nancy - Campus Sciences', 2),
(11, 'Audition',            '2024-05-14', 2024, 'Nancy - Campus Sciences', 2),
(12, 'SelectionClassement', '2024-05-21', 2024, 'Nancy - Campus Sciences', 2),
-- 2025 (Mandat 3)
(13, 'Preselection',        '2025-04-10', 2025, 'Nancy - Campus Sciences', 3),
(14, 'Audition',            '2025-05-12', 2025, 'Nancy - Campus Sciences', 3),
(15, 'SelectionClassement', '2025-05-20', 2025, 'Nancy - Campus Sciences', 3),
-- 2026 Nancy (Mandat 3)
(16, 'Preselection',        '2026-04-14', 2026, 'Nancy - Amphi L3 MIAGE',  3),
(17, 'Audition',            '2026-05-11', 2026, 'Nancy - Salle des Thèses',3),
(18, 'SelectionClassement', '2026-05-19', 2026, 'Nancy - Amphi L3 MIAGE',  3),
-- 2026 Paris (Mandat 5 : seule la 1re réunion est tenue pour tester l'interdiction de vote avant 3 réunions)
(19, 'Preselection',        '2026-04-16', 2026, 'Paris - Campus Jussieu',  5);

INSERT INTO traite_poste (id_reunion, id_poste) VALUES
(1,1),(2,1),(3,1), (1,2),(2,2),(3,2),
(4,3),(5,3),(6,3), (7,4),(8,4),(9,4), (10,5),(11,5),(12,5),
(13,6),(14,6),(15,6),
(16,7),(17,7),(18,7), (16,8),(17,8),(18,8), (16,9),(17,9),(18,9),
(19,10);

-- 14. Présences/absences Nancy 2026 (titulaire 3 absente, suppléant 25 présent)
INSERT INTO participe_reunion (id_reunion, id_personne, est_present, qualite_audition) VALUES
(16, 1,  TRUE,  'Standard'), (16, 2, TRUE, 'Standard'),
(16, 3,  FALSE, 'Standard'), (16, 25, TRUE, 'Standard'),
(16, 4,  TRUE,  'Standard'), (16, 15, TRUE, 'Standard'),
(17, 1,  TRUE,  'MembreAudition'), (17, 2, TRUE, 'MembreAudition'),
(17, 4,  TRUE,  'AuditeurLibre'),  (17, 25, TRUE, 'AuditeurLibre'),
(18, 1,  TRUE,  'Standard'), (18, 2, TRUE, 'Standard');

-- 15. Candidatures (toutes insérées initialement avec admis_audition = NULL avant les 2 rapports !)
INSERT INTO candidature (id_candidature, date_depot, id_personne, id_poste) VALUES
-- Historique Nancy 2018 & 2022-2025 (dont 2 candidats sur NCY-2022-PR-01 pour affectation successive après refus)
(1,  '2018-03-15', 57, 1), -- Amélie Roux (MC à cette date -> PR 2018)
(2,  '2018-03-18', 58, 2), -- Youssef Idrissi (MC 2018)
(3,  '2022-03-12', 57, 3), -- Amélie Roux (rang 1, va refuser)
(19, '2022-03-14', 51, 3), -- Georges Dupont (rang 2, affecté en cascade après refus du rang 1 !)
(4,  '2023-03-10', 59, 4), -- Élodie Garnier (MC 2023)
(5,  '2024-03-14', 57, 5), -- Amélie Roux (MC à date_depot mars 2024 -> recrutée PR en sept 2024 !)
(6,  '2025-03-15', 58, 6), -- Youssef Idrissi (MC 2025)
(7,  '2025-03-16', 59, 6), -- Élodie Garnier (MC 2025)
-- Nancy 2026
(8,  '2026-03-10', 51, 7), -- Georges Dupont (PR)
(9,  '2026-03-11', 52, 7), -- Sophie Laurent (PR)
(10, '2026-03-12', 53, 7), -- Karim Benali   (PR)
(11, '2026-03-13', 13, 7), -- Claire Martin  (PR, membre MC CSE Nancy)
(12, '2026-03-14', 55, 8), -- Nadia Petit    (MC)
(13, '2026-03-15', 59, 8), -- Élodie Garnier (MC)
(14, '2026-03-16', 56, 8), -- Hugo Lefevre   (MC -> double avis négatif -> éliminé automatiquement)
(15, '2026-03-20', 54, 9), -- Lucas Moreau   (ATER, date soutenance prévue 2026-09-15)
-- Paris 2026 (sans rapports complets : permet de tester RG-11 et RG-16 dans 05_tests.sql)
(16, '2026-03-18', 51, 10),
(17, '2026-03-19', 52, 10),
(18, '2026-03-20', 13, 10);

-- 16. Rapports de présélection : EXACTEMENT 2 rapporteurs distincts pour chaque dossier évalué (1..15 et 19)
INSERT INTO rapport (date_redaction, conclusion, est_avis_negatif, commentaire, id_candidature, id_rapporteur, id_presentateur) VALUES
-- Historique 2018 & 2022-2025
('2018-04-02', 'TresFavorable', FALSE, 'Très bon dossier HDR.',       1, 1, 1),
('2018-04-03', 'Favorable',     FALSE, 'Solide expérience.',          1, 2, 2),
('2018-04-02', 'Favorable',     FALSE, 'Bonne thèse.',                2, 1, 1),
('2018-04-03', 'Favorable',     FALSE, 'Bon profil enseignement.',    2, 15, 15),
('2022-04-02', 'TresFavorable', FALSE, 'Dossier PR très solide.',     3, 1, 1),
('2022-04-03', 'Favorable',     FALSE, 'Avis favorable.',             3, 4, 4),
('2022-04-02', 'Favorable',     FALSE, 'Très bonnes publications.',  19, 2, 2),
('2022-04-03', 'Favorable',     FALSE, 'Profil adapté.',             19, 5, 5),
('2023-04-02', 'Favorable',     FALSE, 'Bon profil MC.',              4, 1, 1),
('2023-04-03', 'AAuditionner',  FALSE, 'À auditionner.',              4, 16, 16),
('2024-04-02', 'TresFavorable', FALSE, 'Excellente maturité.',        5, 2, 2),
('2024-04-03', 'TresFavorable', FALSE, 'Avis très favorable.',        5, 6, 6),
('2025-04-02', 'Favorable',     FALSE, 'Bon profil pédagogique.',     6, 1, 1),
('2025-04-03', 'Favorable',     FALSE, 'Avis favorable.',             6, 15, 15),
('2025-04-02', 'Favorable',     FALSE, 'Bon potentiel.',              7, 2, 2),
('2025-04-03', 'Mitige',        FALSE, 'À entendre en audition.',     7, 17, 17),
-- Nancy 2026 (Poste 7 PR : rapporteurs PR/DR uniquement ; rapport 3 présenté par suppléant 25)
('2026-04-05', 'TresFavorable', FALSE, 'Excellent dossier de recherche et HDR solide.',   8, 1, 1),
('2026-04-06', 'Favorable',     FALSE, 'Très bon profil enseignement/recherche.',         8, 3, 25),
('2026-04-05', 'Favorable',     FALSE, 'Belles publications internationales.',            9, 2, 2),
('2026-04-06', 'Mitige',        FALSE, 'Encadrement doctoral encore récent.',             9, 4, 4),
('2026-04-05', 'AAuditionner',  FALSE, 'Profil bien adapté au poste de Nancy.',          10, 5, 5),
('2026-04-06', 'Favorable',     FALSE, 'Forte implication locale.',                      10, 6, 6),
('2026-04-05', 'TresFavorable', FALSE, 'Parcours remarquable, HDR de très haut niveau.', 11, 11, 11),
('2026-04-06', 'Favorable',     FALSE, 'Très bonnes charges administratives.',           11, 12, 12),
-- Nancy 2026 (Poste 8 MC : cand. 14 Hugo Lefevre reçoit 2 avis négatifs => admis_audition = FALSE auto)
('2026-04-07', 'TresFavorable', FALSE, 'Thèse remarquable en bases de données.',         12, 1, 1),
('2026-04-07', 'Favorable',     FALSE, 'Expérience d''enseignement très convaincante.',  12, 15, 15),
('2026-04-07', 'Favorable',     FALSE, 'Bon dossier scientifique.',                      13, 2, 2),
('2026-04-07', 'AAuditionner',  FALSE, 'À entendre lors de l''audition.',                13, 16, 16),
('2026-04-07', 'Defavorable',   TRUE,  'Hors profil du poste.',                          14, 4, 4),
('2026-04-07', 'Defavorable',   TRUE,  'Publications insuffisantes dans le domaine.',    14, 17, 17),
-- Nancy 2026 (Poste 9 ATER)
('2026-04-08', 'Favorable',     FALSE, 'Soutenance de thèse prévue en septembre 2026.',  15, 8, 8),
('2026-04-08', 'Favorable',     FALSE, 'Bon encadrement en TP.',                         15, 18, 18),
-- Paris 2026 : 1 seul rapport sur cand. 17 pour tester que la présélection exige exactement 2 rapporteurs
('2026-04-09', 'Favorable',     FALSE, 'Premier rapport favorable (second en attente).', 17, 7, 7);

-- 17. Décision EXPLICITE de présélection par la commission (NON automatique pour avis non-négatifs !)
--     (cand. 14 est déjà à FALSE par le trigger d'élimination ; cand. 16, 17, 18 restent NULL)
UPDATE candidature SET admis_audition = TRUE
WHERE id_candidature IN (1, 2, 3, 19, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 15);

-- 18. Tours de vote Nancy 2026 (réunion 18 SelectionClassement — 3 réunions chronologiques vérifiées !)
INSERT INTO tour_vote (id_tour_vote, rang_vise, numero_tour, id_poste, id_reunion) VALUES
(1, 1, 1, 7, 18), (2, 1, 2, 7, 18), (3, 2, 1, 7, 18), (4, 3, 1, 7, 18),
(5, 1, 1, 8, 18), (6, 2, 1, 8, 18);

INSERT INTO obtient_voix (id_tour_vote, id_candidature, nb_voix) VALUES
(1, 8, 5), (1, 11, 4), (1, 9, 2), (1, 10, 1),   -- Total = 12 <= 12 (PR)
(2, 8, 7), (2, 11, 5),                           -- Total = 12 <= 12 (PR)
(3, 11, 8), (3, 9, 3), (3, 10, 1),               -- Total = 12 <= 12 (PR)
(4, 9, 9), (4, 10, 3),                           -- Total = 12 <= 12 (PR)
(5, 12, 15), (5, 13, 7),                         -- Total = 22 <= 24 (MC)
(6, 13, 20);                                     -- Total = 20 <= 24 (MC)

-- 19. Résultats d'audition, classements et affectations (dont cascade après refus sur NCY-2022-PR-01 !)
UPDATE candidature SET resultat_audition = 'Exposé très solide',         rang_classement = 1, decision_candidat = 'Accepte'   WHERE id_candidature = 1;
UPDATE candidature SET resultat_audition = 'Bonne prestation',           rang_classement = 1, decision_candidat = 'Accepte'   WHERE id_candidature = 2;
-- Poste 3 (2022) : rang 1 refuse PUIS rang 2 accepte (affectation successive RG-18 !)
UPDATE candidature SET resultat_audition = 'Très bonne audition',        rang_classement = 1, decision_candidat = 'Refuse'    WHERE id_candidature = 3;
UPDATE candidature SET resultat_audition = 'Solide audition PR',         rang_classement = 2, decision_candidat = 'Accepte'   WHERE id_candidature = 19;
UPDATE candidature SET resultat_audition = 'Excellente audition',        rang_classement = 1, decision_candidat = 'Accepte'   WHERE id_candidature = 4;
UPDATE candidature SET resultat_audition = 'Très bon dossier',           rang_classement = 1, decision_candidat = 'Accepte'   WHERE id_candidature = 5;
UPDATE candidature SET resultat_audition = 'Solide pédagogie',           rang_classement = 1, decision_candidat = 'Accepte'   WHERE id_candidature = 6;
UPDATE candidature SET resultat_audition = 'Bon potentiel',              rang_classement = 2, decision_candidat = 'EnAttente' WHERE id_candidature = 7;
-- Nancy 2026
UPDATE candidature SET resultat_audition = 'Exposé remarquable (20 min)',rang_classement = 1, decision_candidat = 'Accepte'   WHERE id_candidature = 8;
UPDATE candidature SET resultat_audition = 'Très bonne maîtrise',        rang_classement = 2, decision_candidat = 'EnAttente' WHERE id_candidature = 11;
UPDATE candidature SET resultat_audition = 'Exposé clair et dynamique',  rang_classement = 3, decision_candidat = 'EnAttente' WHERE id_candidature = 9;
UPDATE candidature SET resultat_audition = 'Bonne audition',             rang_classement = 4, decision_candidat = 'EnAttente' WHERE id_candidature = 10;
UPDATE candidature SET resultat_audition = 'Prestation très convaincante',rang_classement = 1, decision_candidat = 'Accepte'  WHERE id_candidature = 12;
UPDATE candidature SET resultat_audition = 'Exposé solide',              rang_classement = 2, decision_candidat = 'EnAttente' WHERE id_candidature = 13;
UPDATE candidature SET resultat_audition = 'Exposé pédagogique solide',  rang_classement = 1, decision_candidat = 'Accepte'   WHERE id_candidature = 15;

-- 20. Correspondance protégée comptes PostgreSQL authentifiés -> Personne (RG-20)
INSERT INTO compte_utilisateur (nom_compte_pg, id_personne) VALUES
('u_cand_dupont',   51), -- Georges Dupont (candidat)
('u_cand_laurent',  52), -- Sophie Laurent (candidate)
('u_membre_dubois', 15), -- Julie Dubois (Assesseur MC CSE Nancy)
('u_pres_nancy',     1), -- Kamel Smaili (Président CSE Nancy)
('u_pres_grenoble', 29); -- Jean-Luc Faure (Président CSE Grenoble)

-- Synchronisation des séquences SERIAL
SELECT setval(pg_get_serial_sequence('universite',       'id_universite'),       (SELECT MAX(id_universite)       FROM universite));
SELECT setval(pg_get_serial_sequence('personne',         'id_personne'),         (SELECT MAX(id_personne)         FROM personne));
SELECT setval(pg_get_serial_sequence('publication',      'id_publication'),      (SELECT MAX(id_publication)      FROM publication));
SELECT setval(pg_get_serial_sequence('cse',              'id_cse'),              (SELECT MAX(id_cse)              FROM cse));
SELECT setval(pg_get_serial_sequence('mandat',           'id_mandat'),           (SELECT MAX(id_mandat)           FROM mandat));
SELECT setval(pg_get_serial_sequence('poste',            'id_poste'),            (SELECT MAX(id_poste)            FROM poste));
SELECT setval(pg_get_serial_sequence('reunion',          'id_reunion'),          (SELECT MAX(id_reunion)          FROM reunion));
SELECT setval(pg_get_serial_sequence('candidature',      'id_candidature'),      (SELECT MAX(id_candidature)      FROM candidature));
SELECT setval(pg_get_serial_sequence('tour_vote',        'id_tour_vote'),        (SELECT MAX(id_tour_vote)        FROM tour_vote));
