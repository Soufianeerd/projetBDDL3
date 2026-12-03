# Partie II — Dictionnaire des données et Modèle Entité-Association (version auditée finale)

**Notation graphique (`Cours67-84.pdf`, slides 67–84)** : entités rectangulaires avec identifiant souligné, associations ovales avec attributs propres, cardinalités `min,max` sur chaque patte, rôles sur les associations réflexives/ternaires (slide 73), associations multiples entre deux mêmes entités (slides 81–84). Schéma graphique vectoriel compilé : [schema_ea.pdf](modeles/schema_ea.pdf) (source [schema_ea.tex](modeles/schema_ea.tex)).

## 1. Corrections issues des audits (cohérence complète)

1. **Suppression du cycle transitif redondant** : `Poste` et `Reunion` sont rattachés à `Mandat` (lui-même relié en `(1,1)` à `CSE`).
2. **Historisation du grade des personnes (`HistoriqueGrade`)** : retrait de `CorpsActuel` de `Personne` (évite toute redondance et préserve le grade à chaque date sur 12 ans) au profit de l'entité `HistoriqueGrade(IdHistoriqueGrade, Corps, DateDebutGrade, DateFinGrade)` reliée à `Personne` via `DetientGrade (1,n)—(1,1)`.
3. **Date prévisionnelle de soutenance pour les ATER** : `Diplome` comporte `StatutDiplome` (`EnCours`/`Obtenu`), `DateObtention` (si `Obtenu`) et `DateSoutenancePrevue` (si `EnCours`, obligatoire pour un doctorat en cours ATER, §2.1).
4. **Commission ordinaire (24) vs formation restreinte PR (12)** : `Mandat (24,n) — Siege — (0,n) Personne` modélise la commission complète (24 titulaires : 12 `PR_DR` + 12 `MC_CR`, non exclusivement `DR`/`CR`, avec extérieurs et bureau complet `President`/`VicePresident`/`Assesseur`). La formation restreinte PR (12 `PR_DR`) est contrôlée sur les rapports et votes.
5. **Associations multiples et rôles** : `Supplee` (ternaire `Mandat` + 2 rôles `Titulaire`/`Suppleant`, slides 73 et 135) ; `RedigePar (1,1)` et `PresentePar (0,1)` entre `Rapport` et `Personne` (slides 81–84) ; `Evalue (1,1)—(2,2)` entre `Rapport` et `Candidature` (slide 78).

## 2. Les 16 entités

| # | Entité | Identifiant souligné | Autres attributs |
|---:|---|---|---|
| 1 | **Personne** | `IdPersonne` | `Nom`, `Prenom`, `Email` |
| 2 | **HistoriqueGrade** | `IdHistoriqueGrade` | `Corps`, `DateDebutGrade`, `DateFinGrade` |
| 3 | **Universite** | `IdUniversite` | `NomUniversite`, `Ville` |
| 4 | **Discipline** | `NumSectionCNU` | `IntituleDiscipline` |
| 5 | **Diplome** | `IdDiplome` | `TypeDiplome`, `StatutDiplome`, `DateObtention`, `DateSoutenancePrevue`, `Etablissement` |
| 6 | **Qualification** | `IdQualification` | `CorpsQualifie`, `DateDebut`, `DateFin` |
| 7 | **Publication** | `IdPublication` | `Titre`, `TypeSupport`, `NomSupport`, `AnneeParution`, `EstInternationale` |
| 8 | **Enseignement** | `IdEnseignement` | `IntituleCours`, `Niveau`, `VolumeHoraire`, `AnneeUniv`, `Etablissement` |
| 9 | **ChargeAdministrative** | `IdCharge` | `IntituleCharge`, `AnneeDebut`, `AnneeFin`, `Etablissement` |
| 10 | **CSE** | `IdCSE` | `CodeCSE`, `DateCreation` |
| 11 | **Mandat** | `IdMandat` | `DateDebutMandat`, `DateFinMandat` |
| 12 | **Poste** | `IdPoste` | `ReferencePoste`, `TypePoste`, `AnneeRecrutement`, `ProfilPoste` |
| 13 | **Candidature** | `IdCandidature` | `DateDepot`, `AdmisAudition`, `ResultatAudition`, `RangClassement`, `DecisionCandidat` |
| 14 | **Rapport** | `IdRapport` | `DateRedaction`, `Conclusion`, `EstAvisNegatif`, `Commentaire` |
| 15 | **Reunion** | `IdReunion` | `TypeReunion`, `DateReunion`, `AnneeSession`, `Lieu` |
| 16 | **TourVote** | `IdTourVote` | `RangVise`, `NumeroTour` |

## 3. Les 26 associations et cardinalités

1. `DetientGrade` : `Personne (1,n) — (1,1) HistoriqueGrade`
2. `EstRattacheA` : `Personne (0,1) — (0,n) Universite`
3. `PossedeDiplome` : `Personne (0,n) — (1,1) Diplome`
4. `ConcerneDisciplineDip` : `Diplome (1,1) — (0,n) Discipline`
5. `ObtientQualif` : `Personne (0,n) — (1,1) Qualification`
6. `QualifieDans` : `Qualification (1,1) — (0,n) Discipline`
7. `EstAuteur(OrdreAuteur)` : `Personne (0,n) — (1,n) Publication`
8. `AssureEnseignement` : `Personne (0,n) — (1,1) Enseignement`
9. `AssumeCharge` : `Personne (0,n) — (1,1) ChargeAdministrative`
10. `ReleveDe` : `CSE (1,1) — (0,n) Universite`
11. `CouvreDiscipline` : `CSE (1,1) — (0,n) Discipline`
12. `ADureeMandat` : `Mandat (1,1) — (1,n) CSE`
13. `Siege(StatutMembre, College, RoleBureau)` : `Personne (0,n) — (24,n) Mandat`
14. `Supplee` : `Personne [Titulaire] (0,n) — Personne [Suppleant] (0,n) — Mandat (0,n)`
15. `ConcerneMandat` : `Poste (1,1) — (0,n) Mandat`
16. `Depose` : `Personne (0,n) — (1,1) Candidature`
17. `PostuleSur` : `Candidature (1,1) — (0,n) Poste`
18. `OrganiseReunion` : `Reunion (1,1) — (0,n) Mandat`
19. `TraitePoste` : `Reunion (1,n) — (1,3) Poste`
20. `ParticipeReunion(EstPresent, QualiteAudition)` : `Personne (0,n) — (1,n) Reunion`
21. `Evalue` : `Rapport (1,1) — (2,2) Candidature`
22. `RedigePar` : `Rapport (1,1) — (0,n) Personne`
23. `PresentePar` : `Rapport (0,1) — (0,n) Personne`
24. `PorteSurPoste` : `TourVote (1,1) — (0,n) Poste`
25. `SeDerouleLorsDe` : `TourVote (1,1) — (0,n) Reunion`
26. `ObtientVoix(NbVoix)` : `Candidature (0,n) — (1,n) TourVote`
