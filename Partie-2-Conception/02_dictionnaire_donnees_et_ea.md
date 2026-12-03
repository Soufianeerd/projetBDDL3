# Partie II — Dictionnaire des données et Modèle Entité-Association (version auditée)

**Notation graphique (`Cours67-84.pdf`, slides 67–84)** : entités rectangulaires avec identifiant souligné, associations ovales avec attributs propres, cardinalités `min,max` sur chaque patte, rôles sur les associations réflexives/ternaires (slide 73), associations multiples entre deux mêmes entités (slides 81–84). Schéma graphique vectoriel compilé : [schema_ea.pdf](modeles/schema_ea.pdf) (source [schema_ea.tex](modeles/schema_ea.tex)).

## 1. Corrections issues de l'audit

1. **Suppression du cycle transitif redondant** : `Poste` et `Reunion` sont rattachés à `Mandat` (lui-même relié en `(1,1)` à `CSE`). Le modèle comporte **15 entités** et **25 associations**, sans aucune redondance.
2. **Précision de `Diplome` (ATER)** : ajout de `StatutDiplome` (`EnCours`/`Obtenu`) avec `DateObtention` optionnelle lorsque `StatutDiplome = 'EnCours'`.
3. **Commission ordinaire (24) vs formation restreinte PR (12)** : `Mandat` porte `(24,n)` sur `Siege` (24 titulaires : 12 `PR_DR` + 12 `MC_CR`, complétés par des suppléants). La formation restreinte à 12 membres pour les postes `PR` est la restriction au collège `PR_DR` du même mandat, contrôlée par triggers SQL (`02_contraintes.sql`).
4. **Rôles et associations multiples** : `Supplee` (ternaire `Mandat` + 2 rôles `Titulaire`/`Suppleant` sur `Personne`, slides 73 et 135) ; `RedigePar (1,1)` et `PresentePar (0,1)` entre `Rapport` et `Personne` (slides 81–84) ; `Evalue (1,1)-(2,2)` entre `Rapport` et `Candidature` (slide 78).

## 2. Les 15 entités

| # | Entité | Identifiant souligné | Autres attributs |
|---:|---|---|---|
| 1 | **Personne** | `IdPersonne` | `Nom`, `Prenom`, `Email`, `CorpsActuel` |
| 2 | **Universite** | `IdUniversite` | `NomUniversite`, `Ville` |
| 3 | **Discipline** | `NumSectionCNU` | `IntituleDiscipline` |
| 4 | **Diplome** | `IdDiplome` | `TypeDiplome`, `StatutDiplome`, `DateObtention`, `Etablissement` |
| 5 | **Qualification** | `IdQualification` | `CorpsQualifie`, `DateDebut`, `DateFin` |
| 6 | **Publication** | `IdPublication` | `Titre`, `TypeSupport`, `NomSupport`, `AnneeParution`, `EstInternationale` |
| 7 | **Enseignement** | `IdEnseignement` | `IntituleCours`, `Niveau`, `VolumeHoraire`, `AnneeUniv`, `Etablissement` |
| 8 | **ChargeAdministrative** | `IdCharge` | `IntituleCharge`, `AnneeDebut`, `AnneeFin`, `Etablissement` |
| 9 | **CSE** | `IdCSE` | `CodeCSE`, `DateCreation` |
| 10 | **Mandat** | `IdMandat` | `DateDebutMandat`, `DateFinMandat` |
| 11 | **Poste** | `IdPoste` | `ReferencePoste`, `TypePoste`, `AnneeRecrutement`, `ProfilPoste` |
| 12 | **Candidature** | `IdCandidature` | `DateDepot`, `AdmisAudition`, `ResultatAudition`, `RangClassement`, `DecisionCandidat` |
| 13 | **Rapport** | `IdRapport` | `DateRedaction`, `Conclusion`, `EstAvisNegatif`, `Commentaire` |
| 14 | **Reunion** | `IdReunion` | `TypeReunion`, `DateReunion`, `AnneeSession`, `Lieu` |
| 15 | **TourVote** | `IdTourVote` | `RangVise`, `NumeroTour` |

## 3. Les 25 associations et cardinalités

1. `EstRattacheA` : `Personne (0,1) — (0,n) Universite`
2. `PossedeDiplome` : `Personne (0,n) — (1,1) Diplome`
3. `ConcerneDisciplineDip` : `Diplome (1,1) — (0,n) Discipline`
4. `ObtientQualif` : `Personne (0,n) — (1,1) Qualification`
5. `QualifieDans` : `Qualification (1,1) — (0,n) Discipline`
6. `EstAuteur(OrdreAuteur)` : `Personne (0,n) — (1,n) Publication`
7. `AssureEnseignement` : `Personne (0,n) — (1,1) Enseignement`
8. `AssumeCharge` : `Personne (0,n) — (1,1) ChargeAdministrative`
9. `ReleveDe` : `CSE (1,1) — (0,n) Universite`
10. `CouvreDiscipline` : `CSE (1,1) — (0,n) Discipline`
11. `ADureeMandat` : `Mandat (1,1) — (1,n) CSE`
12. `Siege(StatutMembre, College, RoleBureau)` : `Personne (0,n) — (24,n) Mandat`
13. `Supplee` : `Personne [Titulaire] (0,n) — Personne [Suppleant] (0,n) — Mandat (0,n)`
14. `ConcerneMandat` : `Poste (1,1) — (0,n) Mandat`
15. `Depose` : `Personne (0,n) — (1,1) Candidature`
16. `PostuleSur` : `Candidature (1,1) — (0,n) Poste`
17. `OrganiseReunion` : `Reunion (1,1) — (0,n) Mandat`
18. `TraitePoste` : `Reunion (1,n) — (1,3) Poste`
19. `ParticipeReunion(EstPresent, QualiteAudition)` : `Personne (0,n) — (1,n) Reunion`
20. `Evalue` : `Rapport (1,1) — (2,2) Candidature`
21. `RedigePar` : `Rapport (1,1) — (0,n) Personne`
22. `PresentePar` : `Rapport (0,1) — (0,n) Personne`
23. `PorteSurPoste` : `TourVote (1,1) — (0,n) Poste`
24. `SeDerouleLorsDe` : `TourVote (1,1) — (0,n) Reunion`
25. `ObtientVoix(NbVoix)` : `Candidature (0,n) — (1,n) TourVote`
