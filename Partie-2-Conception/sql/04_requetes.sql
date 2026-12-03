-- =============================================================================
-- 04_requetes.sql — Les sept requêtes SQL obligatoires de l'énoncé (a à g)
-- Projet Base de Données L3 MIAGE 2026-2027
-- =============================================================================

SET search_path TO cse, public;

\echo '=== Requête a) Maîtres de conférences qui se présentent à Nancy ==='
-- Objectif : lister sans doublon les personnes de corps actuel 'MC' ayant déposé
--            au moins une candidature sur un poste d'une CSE de Nancy.
SELECT
    p.id_personne,
    p.nom,
    p.prenom,
    p.corps_actuel,
    STRING_AGG(po.reference_poste || ' (' || po.annee_recrutement || ')', ', ' ORDER BY po.annee_recrutement) AS candidatures_nancy
FROM personne p
JOIN candidature ca ON ca.id_personne = p.id_personne
JOIN poste po       ON po.id_poste    = ca.id_poste
JOIN mandat m       ON m.id_mandat    = po.id_mandat
JOIN cse c          ON c.id_cse       = m.id_cse
JOIN universite u   ON u.id_universite = c.id_universite
WHERE p.corps_actuel = 'MC'
  AND u.ville = 'Nancy'
GROUP BY p.id_personne, p.nom, p.prenom, p.corps_actuel
ORDER BY p.nom, p.prenom;

\echo ''
\echo '=== Requête b) Maîtres de conférences qui se présentent à Nancy ET à Paris ==='
-- Objectif : intersection des MC candidats à Nancy et des MC candidats à Paris.
SELECT p.id_personne, p.nom, p.prenom, p.corps_actuel
FROM personne p
JOIN candidature ca ON ca.id_personne = p.id_personne
JOIN poste po       ON po.id_poste    = ca.id_poste
JOIN mandat m       ON m.id_mandat    = po.id_mandat
JOIN cse c          ON c.id_cse       = m.id_cse
JOIN universite u   ON u.id_universite = c.id_universite
WHERE p.corps_actuel = 'MC'
  AND u.ville = 'Nancy'
INTERSECT
SELECT p.id_personne, p.nom, p.prenom, p.corps_actuel
FROM personne p
JOIN candidature ca ON ca.id_personne = p.id_personne
JOIN poste po       ON po.id_poste    = ca.id_poste
JOIN mandat m       ON m.id_mandat    = po.id_mandat
JOIN cse c          ON c.id_cse       = m.id_cse
JOIN universite u   ON u.id_universite = c.id_universite
WHERE p.corps_actuel = 'MC'
  AND u.ville = 'Paris'
ORDER BY nom, prenom;

\echo ''
\echo '=== Requête c) Publications de M. Georges Dupont parues en 2018 ==='
-- Objectif : lister toutes les publications (revues/congrès) dont Georges Dupont
--            est auteur ou co-auteur, parues exactement en 2018.
SELECT
    pub.id_publication,
    pub.titre,
    pub.type_support,
    pub.nom_support,
    pub.annee_parution,
    ea.ordre_auteur
FROM personne p
JOIN est_auteur ea   ON ea.id_personne    = p.id_personne
JOIN publication pub ON pub.id_publication = ea.id_publication
WHERE p.nom = 'Dupont'
  AND p.prenom = 'Georges'
  AND pub.annee_parution = 2018
ORDER BY pub.id_publication;

\echo ''
\echo '=== Requête d) Composition des commissions de spécialistes de Nancy et de Grenoble ==='
-- Objectif : afficher la composition des CSE de Nancy et de Grenoble pour le mandat
--            actif courant (2024-2028) : collège, statut, bureau, origine, extérieur.
SELECT
    ville,
    code_cse,
    date_debut_mandat,
    date_fin_mandat,
    nom,
    prenom,
    corps_actuel,
    college,
    statut_membre,
    role_bureau,
    est_exterieur
FROM v_composition_cse
WHERE ville IN ('Nancy', 'Grenoble')
  AND date_debut_mandat = '2024-09-01'
ORDER BY ville, statut_membre DESC, college DESC,
         CASE role_bureau
              WHEN 'President'     THEN 1
              WHEN 'VicePresident' THEN 2
              WHEN 'Assesseur'     THEN 3
              ELSE 4
         END,
         nom, prenom;

\echo ''
\echo '=== Requête e) Membres de CSE participant à la fois aux commissions de Grenoble et de Nancy ==='
-- Objectif : intersection des membres siégeant dans une CSE de Grenoble et dans une CSE de Nancy.
SELECT p.id_personne, p.nom, p.prenom, p.corps_actuel
FROM personne p
JOIN siege s      ON s.id_personne   = p.id_personne
JOIN mandat m     ON m.id_mandat     = s.id_mandat
JOIN cse c        ON c.id_cse        = m.id_cse
JOIN universite u ON u.id_universite = c.id_universite
WHERE u.ville = 'Grenoble'
INTERSECT
SELECT p.id_personne, p.nom, p.prenom, p.corps_actuel
FROM personne p
JOIN siege s      ON s.id_personne   = p.id_personne
JOIN mandat m     ON m.id_mandat     = s.id_mandat
JOIN cse c        ON c.id_cse        = m.id_cse
JOIN universite u ON u.id_universite = c.id_universite
WHERE u.ville = 'Nancy'
ORDER BY nom, prenom;

\echo ''
\echo '=== Requête f) Classement de la CSE de Nancy en 2018 ==='
-- Objectif : afficher les classements finaux publiés par la CSE de Nancy en 2018.
SELECT
    code_cse,
    annee_recrutement,
    reference_poste,
    type_poste,
    rang_classement,
    nom,
    prenom,
    decision_candidat
FROM v_classements_publics
WHERE ville = 'Nancy'
  AND annee_recrutement = 2018
ORDER BY reference_poste, rang_classement;

\echo ''
\echo '=== Requête g) Classement de la CSE de Nancy pour les cinq dernières années ==='
-- Objectif : afficher les classements finaux de la CSE de Nancy sur les 5 dernières
--            années glissantes (en 2026 : 2022 à 2026 inclus).
SELECT
    code_cse,
    annee_recrutement,
    reference_poste,
    type_poste,
    rang_classement,
    nom,
    prenom,
    decision_candidat
FROM v_classements_publics
WHERE ville = 'Nancy'
  AND annee_recrutement BETWEEN EXTRACT(YEAR FROM CURRENT_DATE)::INT - 4
                            AND EXTRACT(YEAR FROM CURRENT_DATE)::INT
ORDER BY annee_recrutement DESC, reference_poste, rang_classement;
