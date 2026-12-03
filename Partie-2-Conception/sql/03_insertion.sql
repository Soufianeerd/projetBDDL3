-- =============================================================================
-- 03_insertion.sql — Jeu de données fictives cohérent (Nancy, Grenoble, Paris)
-- Couvre toutes les règles métier (24 titulaires, formation restreinte 12 PR,
-- suppléants, double avis négatif, tours de vote, 2018 + 2022-2026) et les 7 requêtes.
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

-- 3. Personnes (identité unique — aucun doublon entre membres, candidats, auteurs)
--    1..12  : 12 PR/DR (10 PR + 2 DR) pour Nancy (dont 2 communs avec Grenoble : 1, 5)
--    13..24 : 12 MC/CR (10 MC + 2 CR) pour Nancy (13=cumul membre+candidat PR ; 14,18 communs Grenoble)
--    25..28 : 4 suppléants pour Nancy (2 PR/DR + 2 MC/CR)
--    29..38 : 10 PR/DR complémentaires pour Grenoble (total 12 avec 1, 5)
--    39..48 : 10 MC/CR complémentaires pour Grenoble (total 12 avec 14, 18)
--    49..50 : 2 suppléants pour Grenoble
--    51..59 : Candidats (dont 51 = M. Georges Dupont, MC, 3 publications en 2018)
INSERT INTO personne (id_personne, nom, prenom, email, corps_actuel, id_universite) VALUES
-- Collège PR/DR Nancy (10 PR + 2 DR, mêlant internes Nancy et extérieurs)
(1,  'Smaili',     'Kamel',     'k.smaili@univ-lorraine.fr',     'PR', 1),
(2,  'Laggoun',    'Amine',     'a.laggoun@univ-lorraine.fr',    'PR', 1),
(3,  'Lefort',     'Hélène',    'h.lefort@univ-lorraine.fr',     'PR', 1),
(4,  'Mercier',    'Philippe',  'p.mercier@univ-lorraine.fr',    'PR', 1),
(5,  'Rousseau',   'Catherine', 'c.rousseau@univ-grenoble.fr',   'PR', 2), -- extérieure Nancy, commune Grenoble
(6,  'Girard',     'Alain',     'a.girard@unistra.fr',           'PR', 4), -- extérieur
(7,  'Fontaine',   'Isabelle',  'i.fontaine@sorbonne.fr',        'PR', 3), -- extérieure
(8,  'Chevalier',  'Bruno',     'b.chevalier@univ-lorraine.fr',  'PR', 1),
(9,  'Perrin',     'Valérie',   'v.perrin@unistra.fr',           'PR', 4), -- extérieure
(10, 'Robin',      'Didier',    'd.robin@univ-lorraine.fr',      'PR', 1),
(11, 'Marchand',   'Olivier',   'o.marchand@cnrs.fr',            'DR', 5), -- DR CNRS extérieur
(12, 'Gauthier',   'Céline',    'c.gauthier@cnrs.fr',            'DR', 5), -- DR CNRS extérieure

-- Collège MC/CR Nancy (10 MC + 2 CR)
(13, 'Martin',     'Claire',    'c.martin@univ-lorraine.fr',     'MC', 1), -- RG-02 : membre CSE Nancy ET candidate PR (Nancy & Paris)
(14, 'Bernard',    'Thomas',    't.bernard@univ-grenoble.fr',    'MC', 2), -- extérieur Nancy, commun Grenoble
(15, 'Dubois',     'Julie',     'j.dubois@univ-lorraine.fr',     'MC', 1),
(16, 'Robert',     'Nicolas',   'n.robert@univ-lorraine.fr',     'MC', 1),
(17, 'Richard',    'Aurélie',   'a.richard@univ-lorraine.fr',    'MC', 1),
(18, 'Durand',     'Sébastien', 's.durand@univ-lorraine.fr',     'MC', 1), -- commun Nancy & Grenoble
(19, 'Simon',      'Mélanie',   'm.simon@unistra.fr',            'MC', 4), -- extérieure
(20, 'Michel',     'François',  'f.michel@sorbonne.fr',          'MC', 3), -- extérieur
(21, 'Lefebvre',   'Caroline',  'c.lefebvre@univ-lorraine.fr',   'MC', 1),
(22, 'Leroy',      'Antoine',   'a.leroy@unistra.fr',            'MC', 4), -- extérieur
(23, 'Roux-CNRS',  'Damien',    'd.roux@cnrs.fr',                'CR', 5), -- CR CNRS
(24, 'Blanc',      'Sandrine',  's.blanc@cnrs.fr',               'CR', 5), -- CR CNRS

-- Suppléants Nancy (2 PR/DR + 2 MC/CR)
(25, 'Vidal',      'Marc',      'm.vidal@univ-lorraine.fr',      'PR', 1),
(26, 'Noel',       'Stéphanie', 's.noel@cnrs.fr',                'DR', 5),
(27, 'Colin',      'Romain',    'r.colin@univ-lorraine.fr',      'MC', 1),
(28, 'Arnaud',     'Laure',     'l.arnaud@cnrs.fr',              'CR', 5),

-- Complément PR/DR Grenoble (10 membres : 8 PR + 2 DR ; + 1 & 5 = 12)
(29, 'Faure',      'Jean-Luc',  'jl.faure@univ-grenoble.fr',     'PR', 2),
(30, 'Andre',      'Nathalie',  'n.andre@univ-grenoble.fr',      'PR', 2),
(31, 'Lambert',    'Christophe','c.lambert@univ-grenoble.fr',    'PR', 2),
(32, 'Bonnet',     'Sylvie',    's.bonnet@univ-grenoble.fr',     'PR', 2),
(33, 'Francois',   'Éric',      'e.francois@sorbonne.fr',        'PR', 3),
(34, 'Martinez',   'Patricia',  'p.martinez@unistra.fr',         'PR', 4),
(35, 'Legrand',    'Gilles',    'g.legrand@univ-grenoble.fr',    'PR', 2),
(36, 'Lemaire',    'Anne',      'a.lemaire@univ-grenoble.fr',    'PR', 2),
(37, 'Meyer',      'Laurent',   'l.meyer@cnrs.fr',               'DR', 5),
(38, 'Dumas',      'Béatrice',  'b.dumas@cnrs.fr',               'DR', 5),

-- Complément MC/CR Grenoble (10 membres : 8 MC + 2 CR ; + 14 & 18 = 12)
(39, 'Henry',      'Benoît',    'b.henry@univ-grenoble.fr',      'MC', 2),
(40, 'Renaud',     'Pauline',   'p.renaud@univ-grenoble.fr',     'MC', 2),
(41, 'Nicolas',    'Julien',    'j.nicolas@univ-grenoble.fr',    'MC', 2),
(42, 'Lacroix',    'Camille',   'c.lacroix@univ-grenoble.fr',    'MC', 2),
(43, 'Fabre',      'Guillaume', 'g.fabre@sorbonne.fr',           'MC', 3),
(44, 'Aubert',     'Claire-L',  'cl.aubert@unistra.fr',          'MC', 4),
(45, 'Picard',     'Mathieu',   'm.picard@univ-grenoble.fr',     'MC', 2),
(46, 'Roger',      'Delphine',  'd.roger@univ-grenoble.fr',      'MC', 2),
(47, 'Roche',      'Vincent',   'v.roche@cnrs.fr',               'CR', 5),
(48, 'Roy',        'Marion',    'm.roy@cnrs.fr',                 'CR', 5),

-- Suppléants Grenoble
(49, 'Barbier',    'Olivier',   'o.barbier@univ-grenoble.fr',    'PR', 2),
(50, 'Brun',       'Cécile',    'c.brun@univ-grenoble.fr',       'MC', 2),

-- Candidats dédiés
(51, 'Dupont',     'Georges',   'g.dupont@unistra.fr',           'MC', 4), -- MC candidat Nancy + Paris ; publications 2018 (req c)
(52, 'Laurent',    'Sophie',    's.laurent@univ-grenoble.fr',    'MC', 2), -- MC candidate Nancy + Paris
(53, 'Benali',     'Karim',     'k.benali@univ-lorraine.fr',     'MC', 1), -- MC candidat Nancy uniquement
(54, 'Moreau',     'Lucas',     'l.moreau@univ-lorraine.fr',     'Doctorant', 1), -- candidat ATER
(55, 'Petit',      'Nadia',     'n.petit@unistra.fr',            'ATER', 4),      -- candidate MC (classée 1re)
(56, 'Lefevre',    'Hugo',      'h.lefevre@sorbonne.fr',         'ATER', 3),      -- candidat MC (2 avis négatifs -> éliminé)
(57, 'Roux',       'Amélie',    'a.roux@unistra.fr',             'MC', 4),        -- candidate PR historique (2018, 2022, 2024)
(58, 'Idrissi',    'Youssef',   'y.idrissi@univ-lorraine.fr',    'ATER', 1),      -- candidat MC historique (2018, 2022, 2025)
(59, 'Garnier',    'Élodie',    'e.garnier@univ-grenoble.fr',    'ATER', 2);      -- candidate MC historique (2023, 2025, 2026)

-- 4. Diplômes (Section 27 Informatique)
INSERT INTO diplome (type_diplome, statut_diplome, date_obtention, etablissement, id_personne, num_section_cnu) VALUES
-- Claire Martin (13) : Doctorat + HDR (PR)
('Doctorat', 'Obtenu',  '2012-11-20', 'Université de Lorraine',    13, 27),
('HDR',      'Obtenu',  '2023-06-15', 'Université de Lorraine',    13, 27),
-- Georges Dupont (51) : Doctorat + HDR (PR)
('Doctorat', 'Obtenu',  '2011-12-05', 'Université de Strasbourg',  51, 27),
('HDR',      'Obtenu',  '2022-11-10', 'Université de Strasbourg',  51, 27),
-- Sophie Laurent (52) : Doctorat + HDR (PR)
('Doctorat', 'Obtenu',  '2013-09-18', 'Université Grenoble Alpes', 52, 27),
('HDR',      'Obtenu',  '2024-01-22', 'Université Grenoble Alpes', 52, 27),
-- Karim Benali (53) : Doctorat + HDR (PR)
('Doctorat', 'Obtenu',  '2014-10-12', 'Université de Lorraine',    53, 27),
('HDR',      'Obtenu',  '2024-11-08', 'Université de Lorraine',    53, 27),
-- Lucas Moreau (54) : Doctorat en cours (ATER)
('Doctorat', 'EnCours', NULL,         'Université de Lorraine',    54, 27),
-- Nadia Petit (55) et Hugo Lefevre (56) : Doctorat obtenu (MC)
('Doctorat', 'Obtenu',  '2024-12-10', 'Université de Strasbourg',  55, 27),
('Doctorat', 'Obtenu',  '2024-11-28', 'Sorbonne Université',       56, 27),
-- Amélie Roux (57) : Doctorat + HDR (historique 2018 & 2022-2024)
('Doctorat', 'Obtenu',  '2007-12-01', 'Université de Strasbourg',  57, 27),
('HDR',      'Obtenu',  '2017-05-15', 'Université de Strasbourg',  57, 27),
-- Youssef Idrissi (58) et Élodie Garnier (59) : Doctorat obtenu (MC)
('Doctorat', 'Obtenu',  '2017-10-20', 'Université de Lorraine',    58, 27),
('Doctorat', 'Obtenu',  '2022-11-14', 'Université Grenoble Alpes', 59, 27);

-- 5. Qualifications CNU (durée exactement 4 ans)
INSERT INTO qualification (corps_qualifie, date_debut, date_fin, id_personne, num_section_cnu) VALUES
('PR', '2024-02-01', '2028-02-01', 13, 27), -- Claire Martin
('PR', '2023-02-01', '2027-02-01', 51, 27), -- Georges Dupont
('PR', '2024-02-01', '2028-02-01', 52, 27), -- Sophie Laurent
('PR', '2025-02-01', '2029-02-01', 53, 27), -- Karim Benali
('MC', '2025-02-01', '2029-02-01', 55, 27), -- Nadia Petit
('MC', '2025-02-01', '2029-02-01', 56, 27), -- Hugo Lefevre
('PR', '2018-02-01', '2022-02-01', 57, 27), -- Amélie Roux (2018)
('PR', '2022-02-01', '2026-02-01', 57, 27), -- Amélie Roux (2022-2024)
('MC', '2018-02-01', '2022-02-01', 58, 27), -- Youssef Idrissi (2018)
('MC', '2022-02-01', '2026-02-01', 58, 27), -- Youssef Idrissi (2022-2025)
('MC', '2023-02-01', '2027-02-01', 59, 27); -- Élodie Garnier (2023-2026)

-- 6. Publications et auteurs (dont 3 publications de M. Georges Dupont en 2018 + 1 en 2021)
INSERT INTO publication (id_publication, titre, type_support, nom_support, annee_parution, est_internationale) VALUES
(1, 'Indexation dynamique par B-arbres en mémoire principale',          'Revue',   'ACM Transactions on Database Systems', 2018, TRUE),
(2, 'Optimisation de requêtes relationnelles sur graphes distribués', 'Congres', 'VLDB International Conference',        2018, TRUE),
(3, 'Contraintes d''intégrité temporelles dans les SGBD relationnels','Revue',   'Information Systems',                  2018, TRUE),
(4, 'Apprentissage automatique pour le choix d''index SQL',           'Congres', 'SIGMOD Conference',                    2021, TRUE),
(5, 'Évaluation de performances des B+-arbres concurrents',           'Revue',   'IEEE TKDE',                            2024, TRUE);

INSERT INTO est_auteur (id_personne, id_publication, ordre_auteur) VALUES
(51, 1, 1), -- Georges Dupont (2018)
(51, 2, 2), -- Georges Dupont (2018, co-auteur)
(13, 2, 1), -- Claire Martin co-auteure de la pub 2
(51, 3, 1), -- Georges Dupont (2018)
(51, 4, 1), -- Georges Dupont (2021 — ne doit PAS sortir dans requête c)
(55, 5, 1); -- Nadia Petit

-- 7. Enseignements et charges administratives (CV des candidats)
INSERT INTO enseignement (intitule_cours, niveau, volume_horaire, annee_univ, etablissement, id_personne) VALUES
('Conception de bases de données', 'L3 MIAGE', 48, '2024-2025', 'Université de Strasbourg', 51),
('Algorithmique avancée',          'M1 Info',  36, '2024-2025', 'Université de Lorraine',   13),
('Systèmes de gestion de BDD',     'L3 Info',  42, '2024-2025', 'Université de Strasbourg', 55);

INSERT INTO charge_administrative (intitule_charge, annee_debut, annee_fin, etablissement, id_personne) VALUES
('Responsable de la Licence 3 MIAGE',       2021, 2025, 'Université de Strasbourg', 51),
('Membre du conseil de département Info',   2022, NULL, 'Université de Lorraine',   13),
('Co-responsable des stages de Master 1',   2023, 2025, 'Université Grenoble Alpes',52);

-- 8. CSE et Mandats (4 ans exactement)
INSERT INTO cse (id_cse, code_cse, date_creation, id_universite, num_section_cnu) VALUES
(1, 'CSE-NANCY-27',    '2010-09-01', 1, 27),
(2, 'CSE-GRENOBLE-27', '2010-09-01', 2, 27),
(3, 'CSE-PARIS-27',    '2010-09-01', 3, 27);

INSERT INTO mandat (id_mandat, date_debut_mandat, date_fin_mandat, id_cse) VALUES
(1, '2016-09-01', '2020-09-01', 1), -- Nancy 2016-2020 (couvre 2018)
(2, '2020-09-01', '2024-09-01', 1), -- Nancy 2020-2024 (couvre 2022, 2023, 2024)
(3, '2024-09-01', '2028-09-01', 1), -- Nancy 2024-2028 (couvre 2025, 2026)
(4, '2024-09-01', '2028-09-01', 2), -- Grenoble 2024-2028 (requêtes d et e)
(5, '2024-09-01', '2028-09-01', 3); -- Paris 2024-2028 (requête b)

-- 9. Composition des CSE (Siege) : 24 titulaires complets (12 PR/DR + 12 MC/CR) + bureau + suppléants
--    Mandats 1, 2, 3 de Nancy : personnes 1..12 (PR_DR) et 13..24 (MC_CR) + suppléants 25..28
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
WHERE m.id_mandat IN (1, 2, 3)
  AND p.id_personne BETWEEN 1 AND 24;

-- Suppléants Nancy (mandats 1, 2, 3)
INSERT INTO siege (id_mandat, id_personne, statut_membre, college, role_bureau)
SELECT m.id_mandat, p.id_personne, 'Suppleant',
       CASE WHEN p.id_personne IN (25, 26) THEN 'PR_DR' ELSE 'MC_CR' END,
       'Aucun'
FROM mandat m
CROSS JOIN personne p
WHERE m.id_mandat IN (1, 2, 3)
  AND p.id_personne BETWEEN 25 AND 28;

-- Mandat 4 de Grenoble : 24 titulaires complets (12 PR/DR + 12 MC/CR)
-- Membres COMMUNS à Grenoble et Nancy : 1 (Kamel Smaili), 5 (Catherine Rousseau),
--                                       14 (Thomas Bernard), 18 (Sébastien Durand)
INSERT INTO siege (id_mandat, id_personne, statut_membre, college, role_bureau)
SELECT 4, p.id_personne, 'Titulaire',
       CASE WHEN p.corps_actuel IN ('PR', 'DR') THEN 'PR_DR' ELSE 'MC_CR' END,
       CASE p.id_personne
            WHEN 29 THEN 'President'
            WHEN 30 THEN 'VicePresident'
            WHEN 39 THEN 'Assesseur'
            ELSE 'Aucun'
       END
FROM personne p
WHERE p.id_personne IN (1, 5, 14, 18)
   OR p.id_personne BETWEEN 29 AND 48;

-- Suppléants Grenoble (mandat 4)
INSERT INTO siege (id_mandat, id_personne, statut_membre, college, role_bureau) VALUES
(4, 49, 'Suppleant', 'PR_DR', 'Aucun'),
(4, 50, 'Suppleant', 'MC_CR', 'Aucun');

-- Mandat 5 de Paris : bureau + membres représentatifs (PR/DR et MC/CR)
INSERT INTO siege (id_mandat, id_personne, statut_membre, college, role_bureau) VALUES
(5, 7,  'Titulaire', 'PR_DR', 'President'),
(5, 33, 'Titulaire', 'PR_DR', 'VicePresident'),
(5, 11, 'Titulaire', 'PR_DR', 'Aucun'),
(5, 20, 'Titulaire', 'MC_CR', 'Assesseur'),
(5, 43, 'Titulaire', 'MC_CR', 'Aucun');

-- 10. Couples Titulaire / Suppléant de même collège (Supplee)
INSERT INTO supplee (id_mandat, id_titulaire, id_suppleant) VALUES
(3, 3,  25), -- PR (Hélène Lefort) suppléée par PR (Marc Vidal) à Nancy
(3, 11, 26), -- DR suppléé par DR
(3, 16, 27), -- MC suppléé par MC
(3, 23, 28), -- CR suppléé par CR
(4, 29, 49), -- PR Grenoble suppléé par PR
(4, 39, 50); -- MC Grenoble suppléé par MC

-- 11. Postes ouverts (2018 pour req. f ; 2022-2026 pour req. g ; Paris 2026 pour req. b)
INSERT INTO poste (id_poste, reference_poste, type_poste, annee_recrutement, profil_poste, id_mandat) VALUES
-- Nancy 2018 (Mandat 1 — requête f)
(1,  'NCY-2018-PR-01',   'PR',   2018, 'Bases de données et systèmes distribués', 1),
(2,  'NCY-2018-MC-02',   'MC',   2018, 'Algorithmique et science des données',    1),
-- Nancy 2022, 2023, 2024 (Mandat 2 — requête g)
(3,  'NCY-2022-PR-01',   'PR',   2022, 'Systèmes d''information et IA',           2),
(4,  'NCY-2023-MC-01',   'MC',   2023, 'Ingénierie des données',                  2),
(5,  'NCY-2024-PR-01',   'PR',   2024, 'Bases de données massives',               2),
-- Nancy 2025, 2026 (Mandat 3 — requêtes a, b, g)
(6,  'NCY-2025-MC-01',   'MC',   2025, 'Réseaux et bases de données',             3),
(7,  'NCY-2026-PR-01',   'PR',   2026, 'Systèmes de gestion de bases de données', 3),
(8,  'NCY-2026-MC-02',   'MC',   2026, 'Conception de systèmes d''information',   3),
(9,  'NCY-2026-ATER-03', 'ATER', 2026, 'Informatique générale L3 MIAGE',          3),
-- Paris 2026 (Mandat 5 — requête b)
(10, 'PAR-2026-PR-01',   'PR',   2026, 'Bases de données avancées',               5);

-- 12. Réunions (3 réunions par session) et association TraitePoste
INSERT INTO reunion (id_reunion, type_reunion, date_reunion, annee_session, lieu, id_mandat) VALUES
-- Session Nancy 2018
(1,  'Preselection',        '2018-04-10', 2018, 'Nancy - Campus Sciences', 1),
(2,  'Audition',            '2018-05-12', 2018, 'Nancy - Campus Sciences', 1),
(3,  'SelectionClassement', '2018-05-20', 2018, 'Nancy - Campus Sciences', 1),
-- Sessions Nancy 2022, 2023, 2024, 2025 (3e réunion de classement)
(4,  'SelectionClassement', '2022-05-18', 2022, 'Nancy - Campus Sciences', 2),
(5,  'SelectionClassement', '2023-05-19', 2023, 'Nancy - Campus Sciences', 2),
(6,  'SelectionClassement', '2024-05-21', 2024, 'Nancy - Campus Sciences', 2),
(7,  'SelectionClassement', '2025-05-20', 2025, 'Nancy - Campus Sciences', 3),
-- Session complète Nancy 2026 (3 réunions traitant les postes 7, 8, 9)
(8,  'Preselection',        '2026-04-14', 2026, 'Nancy - Amphi L3 MIAGE',  3),
(9,  'Audition',            '2026-05-11', 2026, 'Nancy - Salle des Thèses',3),
(10, 'SelectionClassement', '2026-05-19', 2026, 'Nancy - Amphi L3 MIAGE',  3),
-- Session Paris 2026
(11, 'Preselection',        '2026-04-16', 2026, 'Paris - Campus Jussieu',  5);

INSERT INTO traite_poste (id_reunion, id_poste) VALUES
(1, 1), (2, 1), (3, 1),
(1, 2), (2, 2), (3, 2),
(4, 3), (5, 4), (6, 5), (7, 6),
(8, 7), (8, 8), (8, 9),
(9, 7), (9, 8), (9, 9),
(10, 7), (10, 8), (10, 9),
(11, 10);

-- 13. Présences et absences aux réunions Nancy 2026 (titulaire 3 absente, suppléant 25 présent)
INSERT INTO participe_reunion (id_reunion, id_personne, est_present, qualite_audition) VALUES
(8, 1,  TRUE,  'Standard'),
(8, 2,  TRUE,  'Standard'),
(8, 3,  FALSE, 'Standard'),        -- Hélène Lefort absente en présélection
(8, 25, TRUE,  'Standard'),        -- Son suppléant Marc Vidal est présent et présente son rapport !
(8, 4,  TRUE,  'Standard'),
(8, 15, TRUE,  'Standard'),
(9, 1,  TRUE,  'MembreAudition'),
(9, 2,  TRUE,  'MembreAudition'),
(9, 4,  TRUE,  'AuditeurLibre'),   -- Autre membre assistant en auditeur libre (RG-15)
(9, 25, TRUE,  'AuditeurLibre'),   -- Suppléant assistant à l'audition (RG-13)
(10, 1, TRUE,  'Standard'),
(10, 2, TRUE,  'Standard');

-- 14. Candidatures (historique 2018 + 2022-2026 + Nancy & Paris 2026)
--     Note : admis_audition et rang_classement sont renseignés après les rapports pour les cas détaillés 2026,
--     ou directement validés pour l'historique archivé.
INSERT INTO candidature (id_candidature, date_depot, admis_audition, resultat_audition, rang_classement, decision_candidat, id_personne, id_poste) VALUES
-- Nancy 2018 (req. f)
(1,  '2018-03-15', TRUE, 'Exposé très solide', 1, 'Accepte',   57, 1), -- Amélie Roux classée 1re PR 2018
(2,  '2018-03-18', TRUE, 'Bonne prestation',   1, 'Accepte',   58, 2), -- Youssef Idrissi classé 1er MC 2018
-- Nancy 2022, 2023, 2024, 2025 (req. g)
(3,  '2022-03-12', TRUE, 'Très bonne audition',1, 'Refuse',    57, 3), -- 1re refuse (test RG-18)
(4,  '2023-03-10', TRUE, 'Excellente audition',1, 'Accepte',   59, 4),
(5,  '2024-03-14', TRUE, 'Très bon dossier',   1, 'Accepte',   57, 5),
(6,  '2025-03-15', TRUE, 'Solide pédagogie',   1, 'Accepte',   58, 6),
(7,  '2025-03-16', TRUE, 'Bon potentiel',      2, 'EnAttente', 59, 6),
-- Nancy 2026 — Poste PR (id_poste = 7) : 4 MC candidats (dont Claire Martin RG-02 et Georges Dupont)
(8,  '2026-03-10', NULL, NULL, NULL, 'EnAttente', 51, 7), -- Georges Dupont (MC, Nancy + Paris)
(9,  '2026-03-11', NULL, NULL, NULL, 'EnAttente', 52, 7), -- Sophie Laurent (MC, Nancy + Paris)
(10, '2026-03-12', NULL, NULL, NULL, 'EnAttente', 53, 7), -- Karim Benali   (MC, Nancy seul)
(11, '2026-03-13', NULL, NULL, NULL, 'EnAttente', 13, 7), -- Claire Martin  (MC membre CSE Nancy + candidate PR Nancy & Paris)
-- Nancy 2026 — Poste MC (id_poste = 8) : 3 candidats dont un éliminé par 2 avis négatifs (56)
(12, '2026-03-14', NULL, NULL, NULL, 'EnAttente', 55, 8), -- Nadia Petit
(13, '2026-03-15', NULL, NULL, NULL, 'EnAttente', 59, 8), -- Élodie Garnier
(14, '2026-03-16', NULL, NULL, NULL, 'EnAttente', 56, 8), -- Hugo Lefevre (2 avis négatifs -> éliminé automatiquement!)
-- Nancy 2026 — Poste ATER (id_poste = 9)
(15, '2026-03-20', NULL, NULL, NULL, 'EnAttente', 54, 9), -- Lucas Moreau (doctorant)
-- Paris 2026 — Poste PR (id_poste = 10) : Georges Dupont, Sophie Laurent, Claire Martin (req. b)
(16, '2026-03-18', NULL, NULL, NULL, 'EnAttente', 51, 10),
(17, '2026-03-19', NULL, NULL, NULL, 'EnAttente', 52, 10),
(18, '2026-03-20', NULL, NULL, NULL, 'EnAttente', 13, 10);

-- 15. Rapports de présélection (2 par candidature Nancy 2026)
--     Poste 7 (PR) : uniquement rapporteurs du collège PR_DR (formation restreinte 12 membres!)
--     Note : rapporteur 3 (Hélène Lefort) absente -> présenté par son suppléant officiel 25 (Marc Vidal)!
INSERT INTO rapport (date_redaction, conclusion, est_avis_negatif, commentaire, id_candidature, id_rapporteur, id_presentateur) VALUES
-- Candidature 8 (Georges Dupont, PR) : 2 avis positifs -> admis_audition = TRUE
('2026-04-05', 'TresFavorable', FALSE, 'Excellent dossier de recherche et HDR solide.',  8, 1, 1),
('2026-04-06', 'Favorable',     FALSE, 'Très bon profil enseignement/recherche.',        8, 3, 25), -- présenté par suppléant 25 !
-- Candidature 9 (Sophie Laurent, PR) : 1 favorable + 1 mitigé -> admis_audition = TRUE
('2026-04-05', 'Favorable',     FALSE, 'Belles publications internationales.',           9, 2, 2),
('2026-04-06', 'Mitige',        FALSE, 'Encadrement doctoral encore récent.',            9, 4, 4),
-- Candidature 10 (Karim Benali, PR) : 2 avis favorables -> admis_audition = TRUE
('2026-04-05', 'AAuditionner',  FALSE, 'Profil bien adapté au poste de Nancy.',         10, 5, 5),
('2026-04-06', 'Favorable',     FALSE, 'Forte implication locale.',                     10, 6, 6),
-- Candidature 11 (Claire Martin, PR, membre MC de la CSE) : rapportée uniquement par PR/DR (11, 12)
('2026-04-05', 'TresFavorable', FALSE, 'Parcours remarquable, HDR de très haut niveau.',11, 11, 11),
('2026-04-06', 'Favorable',     FALSE, 'Très bonnes charges administratives.',          11, 12, 12),
-- Candidature 12 (Nadia Petit, MC) : rapportée par 1 PR + 1 MC -> admis_audition = TRUE
('2026-04-07', 'TresFavorable', FALSE, 'Thèse remarquable en bases de données.',        12, 1, 1),
('2026-04-07', 'Favorable',     FALSE, 'Expérience d''enseignement très convaincante.', 12, 15, 15),
-- Candidature 13 (Élodie Garnier, MC) -> admis_audition = TRUE
('2026-04-07', 'Favorable',     FALSE, 'Bon dossier scientifique.',                     13, 2, 2),
('2026-04-07', 'AAuditionner',  FALSE, 'À entendre lors de l''audition.',               13, 16, 16),
-- Candidature 14 (Hugo Lefevre, MC) : DOUBLE AVIS NÉGATIF -> admis_audition passe automatiquement à FALSE !
('2026-04-07', 'Defavorable',   TRUE,  'Hors profil du poste.',                         14, 4, 4),
('2026-04-07', 'Defavorable',   TRUE,  'Publications insuffisantes dans le domaine.',   14, 17, 17),
-- Candidature 15 (Lucas Moreau, ATER) -> admis_audition = TRUE
('2026-04-08', 'Favorable',     FALSE, 'Soutenance de thèse prévue en septembre 2026.', 15, 8, 8),
('2026-04-08', 'Favorable',     FALSE, 'Bon encadrement en TP.',                        15, 18, 18);

-- 16. Tours de vote de la 3e réunion Nancy 2026 (id_reunion = 10)
--     Poste 7 (PR, formation restreinte : max 12 voix par tour !)
INSERT INTO tour_vote (id_tour_vote, rang_vise, numero_tour, id_poste, id_reunion) VALUES
(1, 1, 1, 7, 10), -- Poste PR : 1er tour pour la 1re place (aucune majorité absolue)
(2, 1, 2, 7, 10), -- Poste PR : 2e tour pour la 1re place (Georges Dupont élu 1er)
(3, 2, 1, 7, 10), -- Poste PR : 1er tour pour la 2e place (Claire Martin élue 2e)
(4, 3, 1, 7, 10), -- Poste PR : 1er tour pour la 3e place (Sophie Laurent élue 3e)
(5, 1, 1, 8, 10), -- Poste MC : 1er tour pour la 1re place (formation plénière <= 24 voix)
(6, 2, 1, 8, 10); -- Poste MC : 1er tour pour la 2e place

INSERT INTO obtient_voix (id_tour_vote, id_candidature, nb_voix) VALUES
-- Tour 1, rang 1, poste PR (total = 12 voix <= 12)
(1, 8,  5), -- Georges Dupont
(1, 11, 4), -- Claire Martin
(1, 9,  2), -- Sophie Laurent
(1, 10, 1), -- Karim Benali
-- Tour 2, rang 1, poste PR (total = 12 voix <= 12)
(2, 8,  7), -- Georges Dupont remporte le rang 1
(2, 11, 5), -- Claire Martin
-- Tour 1, rang 2, poste PR (total = 12 voix <= 12)
(3, 11, 8), -- Claire Martin remporte le rang 2
(3, 9,  3),
(3, 10, 1),
-- Tour 1, rang 3, poste PR (total = 12 voix <= 12)
(4, 9,  9), -- Sophie Laurent remporte le rang 3
(4, 10, 3),
-- Tour 1, rang 1, poste MC (total = 22 voix <= 24)
(5, 12, 15), -- Nadia Petit remporte le rang 1
(5, 13, 7),
-- Tour 1, rang 2, poste MC (total = 22 voix <= 24)
(6, 13, 20); -- Élodie Garnier remporte le rang 2

-- 17. Enregistrement des résultats d'audition et du classement final 2026
UPDATE candidature SET resultat_audition = 'Exposé remarquable (20 min + questions)', rang_classement = 1, decision_candidat = 'Accepte'   WHERE id_candidature = 8;
UPDATE candidature SET resultat_audition = 'Très bonne maîtrise scientifique',        rang_classement = 2, decision_candidat = 'EnAttente' WHERE id_candidature = 11;
UPDATE candidature SET resultat_audition = 'Exposé clair et dynamique',               rang_classement = 3, decision_candidat = 'EnAttente' WHERE id_candidature = 9;
UPDATE candidature SET resultat_audition = 'Bonne audition',                          rang_classement = 4, decision_candidat = 'EnAttente' WHERE id_candidature = 10;
UPDATE candidature SET resultat_audition = 'Prestation très convaincante',            rang_classement = 1, decision_candidat = 'Accepte'   WHERE id_candidature = 12;
UPDATE candidature SET resultat_audition = 'Exposé solide',                           rang_classement = 2, decision_candidat = 'EnAttente' WHERE id_candidature = 13;
UPDATE candidature SET resultat_audition = 'Exposé pédagogique satisfaisant',         rang_classement = 1, decision_candidat = 'Accepte'   WHERE id_candidature = 15;

-- Synchronisation des séquences SERIAL après insertions à IDs explicites
SELECT setval(pg_get_serial_sequence('universite',  'id_universite'),  (SELECT MAX(id_universite)  FROM universite));
SELECT setval(pg_get_serial_sequence('personne',    'id_personne'),    (SELECT MAX(id_personne)    FROM personne));
SELECT setval(pg_get_serial_sequence('publication', 'id_publication'), (SELECT MAX(id_publication) FROM publication));
SELECT setval(pg_get_serial_sequence('cse',         'id_cse'),         (SELECT MAX(id_cse)         FROM cse));
SELECT setval(pg_get_serial_sequence('mandat',      'id_mandat'),      (SELECT MAX(id_mandat)      FROM mandat));
SELECT setval(pg_get_serial_sequence('poste',       'id_poste'),       (SELECT MAX(id_poste)       FROM poste));
SELECT setval(pg_get_serial_sequence('reunion',     'id_reunion'),     (SELECT MAX(id_reunion)     FROM reunion));
SELECT setval(pg_get_serial_sequence('candidature', 'id_candidature'), (SELECT MAX(id_candidature) FROM candidature));
SELECT setval(pg_get_serial_sequence('tour_vote',   'id_tour_vote'),   (SELECT MAX(id_tour_vote)   FROM tour_vote));
