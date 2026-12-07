-- =============================================================================
-- 04_requetes.sql — The seven required SQL queries (a to g)
-- Dynamic temporal windows and rank history verified.
-- =============================================================================

SET search_path TO cse, public;

\echo '=== Query a) Associate Professors (MC) applying in Nancy ==='
-- Uses `fn_corps_a_date(p.id_personne, ca.date_depot) = ''MC''` (actual rank
-- at application date, tracked via `historique_grade`).
SELECT
    p.id_personne,
    p.nom,
    p.prenom,
    STRING_AGG(po.reference_poste || ' (' || po.annee_recrutement || ')', ', '
               ORDER BY po.annee_recrutement) AS candidatures_nancy
FROM personne p
JOIN candidature ca ON ca.id_personne = p.id_personne
JOIN poste po       ON po.id_poste    = ca.id_poste
JOIN mandat m       ON m.id_mandat    = po.id_mandat
JOIN cse c          ON c.id_cse       = m.id_cse
JOIN universite u   ON u.id_universite = c.id_universite
WHERE fn_corps_a_date(p.id_personne, ca.date_depot) = 'MC'
  AND u.ville = 'Nancy'
GROUP BY p.id_personne, p.nom, p.prenom
ORDER BY p.nom, p.prenom;

\echo ''
\echo '=== Query b) Associate Professors (MC) applying in BOTH Nancy and Paris ==='
SELECT p.id_personne, p.nom, p.prenom
FROM personne p
JOIN candidature ca ON ca.id_personne = p.id_personne
JOIN poste po       ON po.id_poste    = ca.id_poste
JOIN mandat m       ON m.id_mandat    = po.id_mandat
JOIN cse c          ON c.id_cse       = m.id_cse
JOIN universite u   ON u.id_universite = c.id_universite
WHERE fn_corps_a_date(p.id_personne, ca.date_depot) = 'MC'
  AND u.ville = 'Nancy'
INTERSECT
SELECT p.id_personne, p.nom, p.prenom
FROM personne p
JOIN candidature ca ON ca.id_personne = p.id_personne
JOIN poste po       ON po.id_poste    = ca.id_poste
JOIN mandat m       ON m.id_mandat    = po.id_mandat
JOIN cse c          ON c.id_cse       = m.id_cse
JOIN universite u   ON u.id_universite = c.id_universite
WHERE fn_corps_a_date(p.id_personne, ca.date_depot) = 'MC'
  AND u.ville = 'Paris'
ORDER BY nom, prenom;

\echo ''
\echo '=== Query c) Publications of Mr. Georges Dupont published in 2018 ==='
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
\echo '=== Query d) Composition of Nancy and Grenoble CSE committees (current active mandate) ==='
-- Dynamic temporal scope: active mandate at CURRENT_DATE (no hard-coded date).
SELECT
    ville,
    code_cse,
    date_debut_mandat,
    date_fin_mandat,
    nom,
    prenom,
    corps_au_mandat,
    college,
    statut_membre,
    role_bureau,
    est_exterieur
FROM v_composition_cse
WHERE ville IN ('Nancy', 'Grenoble')
  AND CURRENT_DATE BETWEEN date_debut_mandat AND date_fin_mandat
ORDER BY ville, statut_membre DESC, college DESC,
         CASE role_bureau
              WHEN 'President'     THEN 1
              WHEN 'VicePresident' THEN 2
              WHEN 'Assesseur'     THEN 3
              ELSE 4
         END,
         nom, prenom;

\echo ''
\echo '=== Query e) Members sitting on BOTH Grenoble and Nancy CSE committees (active mandate) ==='
-- Dynamic temporal scope: ensures simultaneous membership on active mandates.
SELECT p.id_personne, p.nom, p.prenom, fn_corps_a_date(p.id_personne, CURRENT_DATE) AS corps_actuel
FROM personne p
JOIN siege s      ON s.id_personne   = p.id_personne
JOIN mandat m     ON m.id_mandat     = s.id_mandat
JOIN cse c        ON c.id_cse        = m.id_cse
JOIN universite u ON u.id_universite = c.id_universite
WHERE u.ville = 'Grenoble'
  AND CURRENT_DATE BETWEEN m.date_debut_mandat AND m.date_fin_mandat
INTERSECT
SELECT p.id_personne, p.nom, p.prenom, fn_corps_a_date(p.id_personne, CURRENT_DATE) AS corps_actuel
FROM personne p
JOIN siege s      ON s.id_personne   = p.id_personne
JOIN mandat m     ON m.id_mandat     = s.id_mandat
JOIN cse c        ON c.id_cse        = m.id_cse
JOIN universite u ON u.id_universite = c.id_universite
WHERE u.ville = 'Nancy'
  AND CURRENT_DATE BETWEEN m.date_debut_mandat AND m.date_fin_mandat
ORDER BY nom, prenom;

\echo ''
\echo '=== Query f) Ranking of the Nancy CSE committee in 2018 ==='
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
\echo '=== Query g) Ranking of the Nancy CSE committee over the last five years ==='
-- Dynamic temporal scope: 5 inclusive calendar years (in 2026: 2022 to 2026).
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
