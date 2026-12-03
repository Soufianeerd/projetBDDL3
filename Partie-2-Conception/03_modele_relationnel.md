# Partie II — Passage du modèle Entité-Association au modèle relationnel

**Méthode strictement appliquée (`Cours124-142.pdf`, slides 129–142)** :
1. **Étape 1 (slide 132)** : Transformation de chaque entité en relation (nom de l'entité + attributs, identifiant souligné).
2. **Étape 2 (slides 132 & 135)** : Transformation de chaque association en relation (identifiants des entités participantes + attributs propres ; usage de **synonymes** pour les rôles distincts d'une même entité, comme `EnfPère(NumEnf, NumPère)` slide 135).
3. **Étape 3 (slides 133–137)** : Simplification des relations :
   - **Examen des clés** pour ne conserver que les **clés minimales** (slide 131 & 134) ;
   - **Fusion des relations de même clé** (slides 133, 134, 137).
4. **Analyse des dépendances fonctionnelles (slides 129–131, 139–142)** et des **contraintes d'intégrité (slide 138)**.

---

## Étape 1 — Transformation des 15 entités en relations

1. `Personne(`**`IdPersonne`**`, Nom, Prenom, Email, CorpsActuel)`
2. `Universite(`**`IdUniversite`**`, NomUniversite, Ville)`
3. `Discipline(`**`NumSectionCNU`**`, IntituleDiscipline)`
4. `Diplome(`**`IdDiplome`**`, TypeDiplome, StatutDiplome, DateObtention, Etablissement)`
5. `Qualification(`**`IdQualification`**`, CorpsQualifie, DateDebut, DateFin)`
6. `Publication(`**`IdPublication`**`, Titre, TypeSupport, NomSupport, AnneeParution, EstInternationale)`
7. `Enseignement(`**`IdEnseignement`**`, IntituleCours, Niveau, VolumeHoraire, AnneeUniv, Etablissement)`
8. `ChargeAdministrative(`**`IdCharge`**`, IntituleCharge, AnneeDebut, AnneeFin, Etablissement)`
9. `CSE(`**`IdCSE`**`, CodeCSE, DateCreation)`
10. `Mandat(`**`IdMandat`**`, DateDebutMandat, DateFinMandat)`
11. `Poste(`**`IdPoste`**`, ReferencePoste, TypePoste, AnneeRecrutement, ProfilPoste)`
12. `Candidature(`**`IdCandidature`**`, DateDepot, AdmisAudition, ResultatAudition, RangClassement, DecisionCandidat)`
13. `Rapport(`**`IdRapport`**`, DateRedaction, Conclusion, EstAvisNegatif, Commentaire)`
14. `Reunion(`**`IdReunion`**`, TypeReunion, DateReunion, AnneeSession, Lieu)`
15. `TourVote(`**`IdTourVote`**`, RangVise, NumeroTour)`

---

## Étape 2 — Transformation brute des 25 associations en relations

Avant simplification, chaque association devient une relation ayant pour clé l'union des identifiants des entités participantes :

| # | Relation brute issue de l'association | Cardinalités E/A | Clé brute | Clé minimale après examen (slide 133) | Justification de la clé minimale |
|---:|---|---|---|---|---|
| 1 | `EstRattacheA(IdPersonne, IdUniversite)` | `0,1` — `0,n` | `(IdPersonne, IdUniversite)` | **`IdPersonne`** | Une personne est rattachée à au plus 1 établissement d'origine (`IdPersonne → IdUniversite`). |
| 2 | `PossedeDiplome(IdDiplome, IdPersonne)` | `1,1` — `0,n` | `(IdDiplome, IdPersonne)` | **`IdDiplome`** | Un diplôme appartient à exactement 1 personne (`IdDiplome → IdPersonne`). |
| 3 | `ConcerneDisciplineDip(IdDiplome, NumSectionCNU)` | `1,1` — `0,n` | `(IdDiplome, NumSectionCNU)` | **`IdDiplome`** | Un diplôme relève d'une unique discipline (`IdDiplome → NumSectionCNU`). |
| 4 | `ObtientQualif(IdQualification, IdPersonne)` | `1,1` — `0,n` | `(IdQualification, IdPersonne)` | **`IdQualification`** | Une qualification appartient à 1 personne (`IdQualification → IdPersonne`). |
| 5 | `QualifieDans(IdQualification, NumSectionCNU)` | `1,1` — `0,n` | `(IdQualification, NumSectionCNU)` | **`IdQualification`** | Une qualification porte sur 1 section CNU (`IdQualification → NumSectionCNU`). |
| 6 | `EstAuteur(IdPersonne, IdPublication, OrdreAuteur)` | `0,n` — `1,n` | `(IdPersonne, IdPublication)` | **`(IdPersonne, IdPublication)`** | Association `n:m` : clé déjà minimale (conservée). |
| 7 | `AssureEnseignement(IdEnseignement, IdPersonne)` | `1,1` — `0,n` | `(IdEnseignement, IdPersonne)` | **`IdEnseignement`** | Un enseignement du CV appartient à 1 personne (`IdEnseignement → IdPersonne`). |
| 8 | `AssumeCharge(IdCharge, IdPersonne)` | `1,1` — `0,n` | `(IdCharge, IdPersonne)` | **`IdCharge`** | Une charge du CV appartient à 1 personne (`IdCharge → IdPersonne`). |
| 9 | `ReleveDe(IdCSE, IdUniversite)` | `1,1` — `0,n` | `(IdCSE, IdUniversite)` | **`IdCSE`** | Une CSE dépend d'une unique université (`IdCSE → IdUniversite`). |
| 10 | `CouvreDiscipline(IdCSE, NumSectionCNU)` | `1,1` — `0,n` | `(IdCSE, NumSectionCNU)` | **`IdCSE`** | Une CSE couvre une unique section CNU (`IdCSE → NumSectionCNU`). |
| 11 | `ADureeMandat(IdMandat, IdCSE)` | `1,1` — `1,n` | `(IdMandat, IdCSE)` | **`IdMandat`** | Un mandat appartient à une unique CSE (`IdMandat → IdCSE`). |
| 12 | `Siege(IdMandat, IdPersonne, StatutMembre, College, RoleBureau)` | `24,n` — `0,n` | `(IdMandat, IdPersonne)` | **`(IdMandat, IdPersonne)`** | Association `n:m` : une personne siège au plus une fois par mandat (conservée). |
| 13 | `Supplee(IdMandat, IdTitulaire, IdSuppleant)` *(synonymes, slide 135)* | ternaire `0,n` | `(IdMandat, IdTitulaire, IdSuppleant)` | **`(IdMandat, IdTitulaire)`** | Pour un mandat donné, un titulaire a au plus un suppléant (`(IdMandat, IdTitulaire) → IdSuppleant`) ; `(IdMandat, IdSuppleant)` est aussi clé candidate (`UNIQUE`). |
| 14 | `ConcerneMandat(IdPoste, IdMandat)` | `1,1` — `0,n` | `(IdPoste, IdMandat)` | **`IdPoste`** | Un poste est ouvert dans un unique mandat (`IdPoste → IdMandat`). |
| 15 | `Depose(IdCandidature, IdPersonne)` | `1,1` — `0,n` | `(IdCandidature, IdPersonne)` | **`IdCandidature`** | Une candidature est déposée par 1 personne (`IdCandidature → IdPersonne`). |
| 16 | `PostuleSur(IdCandidature, IdPoste)` | `1,1` — `0,n` | `(IdCandidature, IdPoste)` | **`IdCandidature`** | Une candidature concerne 1 poste (`IdCandidature → IdPoste`) ; `(IdPersonne, IdPoste)` est clé candidate (`UNIQUE`). |
| 17 | `OrganiseReunion(IdReunion, IdMandat)` | `1,1` — `0,n` | `(IdReunion, IdMandat)` | **`IdReunion`** | Une réunion est organisée dans un unique mandat (`IdReunion → IdMandat`). |
| 18 | `TraitePoste(IdReunion, IdPoste)` | `1,n` — `1,3` | `(IdReunion, IdPoste)` | **`(IdReunion, IdPoste)`** | Association `n:m` : une réunion traite plusieurs postes, un poste passe par 1 à 3 réunions (conservée). |
| 19 | `ParticipeReunion(IdReunion, IdPersonne, EstPresent, QualiteAudition)` | `1,n` — `0,n` | `(IdReunion, IdPersonne)` | **`(IdReunion, IdPersonne)`** | Association `n:m` : présence/absence et qualité en audition par membre et par réunion (conservée). |
| 20 | `Evalue(IdRapport, IdCandidature)` | `1,1` — `2,2` | `(IdRapport, IdCandidature)` | **`IdRapport`** | Un rapport évalue exactement 1 candidature (`IdRapport → IdCandidature`). |
| 21 | `RedigePar(IdRapport, IdRapporteur)` *(synonyme)* | `1,1` — `0,n` | `(IdRapport, IdRapporteur)` | **`IdRapport`** | Un rapport est rédigé par 1 rapporteur (`IdRapport → IdRapporteur`). |
| 22 | `PresentePar(IdRapport, IdPresentateur)` *(synonyme)* | `0,1` — `0,n` | `(IdRapport, IdPresentateur)` | **`IdRapport`** | Un rapport est présenté en séance par au plus 1 personne (`IdRapport → IdPresentateur`, nullable avant séance). |
| 23 | `PorteSurPoste(IdTourVote, IdPoste)` | `1,1` — `0,n` | `(IdTourVote, IdPoste)` | **`IdTourVote`** | Un tour de vote porte sur 1 poste (`IdTourVote → IdPoste`). |
| 24 | `SeDerouleLorsDe(IdTourVote, IdReunion)` | `1,1` — `0,n` | `(IdTourVote, IdReunion)` | **`IdTourVote`** | Un tour de vote a lieu lors d'une unique réunion (`IdTourVote → IdReunion`). |
| 25 | `ObtientVoix(IdTourVote, IdCandidature, NbVoix)` | `1,n` — `0,n` | `(IdTourVote, IdCandidature)` | **`(IdTourVote, IdCandidature)`** | Association `n:m` : un candidat obtient un nombre de voix à chaque tour (conservée). |

---

## Étape 3 — Fusion des relations de même clé et schéma relationnel final (21 relations)

Conformément aux slides 133–137 (`Cours124-142.pdf`), toute relation issue d'une association ayant la même clé minimale qu'une relation issue d'une entité est **fusionnée** dans celle-ci (les attributs migrés deviennent des clés étrangères notées `#`). Les 6 relations d'associations `n:m` (ou ternaire) conservent leur propre table.

### Relations finales (15 entités enrichies + 6 associations = **21 relations**)

1. **`Universite`**(`<u>IdUniversite</u>`, `NomUniversite`, `Ville`)
2. **`Discipline`**(`<u>NumSectionCNU</u>`, `IntituleDiscipline`)
3. **`Personne`**(`<u>IdPersonne</u>`, `Nom`, `Prenom`, `Email`, `CorpsActuel`, `#IdUniversite`)  
   *Fusion : `Personne` + `EstRattacheA` (`#IdUniversite` nullable si candidat externe sans rattachement universitaire).*
4. **`Diplome`**(`<u>IdDiplome</u>`, `TypeDiplome`, `StatutDiplome`, `DateObtention`, `Etablissement`, `#IdPersonne`, `#NumSectionCNU`)  
   *Fusion : `Diplome` + `PossedeDiplome` + `ConcerneDisciplineDip`.*
5. **`Qualification`**(`<u>IdQualification</u>`, `CorpsQualifie`, `DateDebut`, `DateFin`, `#IdPersonne`, `#NumSectionCNU`)  
   *Fusion : `Qualification` + `ObtientQualif` + `QualifieDans`.*
6. **`Publication`**(`<u>IdPublication</u>`, `Titre`, `TypeSupport`, `NomSupport`, `AnneeParution`, `EstInternationale`)
7. **`EstAuteur`**(`<u>#IdPersonne, #IdPublication</u>`, `OrdreAuteur`)
8. **`Enseignement`**(`<u>IdEnseignement</u>`, `IntituleCours`, `Niveau`, `VolumeHoraire`, `AnneeUniv`, `Etablissement`, `#IdPersonne`)  
   *Fusion : `Enseignement` + `AssureEnseignement`.*
9. **`ChargeAdministrative`**(`<u>IdCharge</u>`, `IntituleCharge`, `AnneeDebut`, `AnneeFin`, `Etablissement`, `#IdPersonne`)  
   *Fusion : `ChargeAdministrative` + `AssumeCharge`.*
10. **`CSE`**(`<u>IdCSE</u>`, `CodeCSE`, `DateCreation`, `#IdUniversite`, `#NumSectionCNU`)  
    *Fusion : `CSE` + `ReleveDe` + `CouvreDiscipline`. Clé candidate : `(IdUniversite, NumSectionCNU)`.*
11. **`Mandat`**(`<u>IdMandat</u>`, `DateDebutMandat`, `DateFinMandat`, `#IdCSE`)  
    *Fusion : `Mandat` + `ADureeMandat`.*
12. **`Siege`**(`<u>#IdMandat, #IdPersonne</u>`, `StatutMembre`, `College`, `RoleBureau`)
13. **`Supplee`**(`<u>#IdMandat, #IdTitulaire</u>`, `#IdSuppleant`)  
    *Clé candidate : `(IdMandat, IdSuppleant)` ; clés étrangères composites vers `Siege(IdMandat, IdPersonne)` garantissant que titulaire et suppléant siègent bien dans le même mandat.*
14. **`Poste`**(`<u>IdPoste</u>`, `ReferencePoste`, `TypePoste`, `AnneeRecrutement`, `ProfilPoste`, `#IdMandat`)  
    *Fusion : `Poste` + `ConcerneMandat`.*
15. **`Candidature`**(`<u>IdCandidature</u>`, `DateDepot`, `AdmisAudition`, `ResultatAudition`, `RangClassement`, `DecisionCandidat`, `#IdPersonne`, `#IdPoste`)  
    *Fusion : `Candidature` + `Depose` + `PostuleSur`. Clé candidate : `(IdPersonne, IdPoste)` ; unicité partielle `(IdPoste, RangClassement)` lorsque `RangClassement IS NOT NULL`.*
16. **`Reunion`**(`<u>IdReunion</u>`, `TypeReunion`, `DateReunion`, `AnneeSession`, `Lieu`, `#IdMandat`)  
    *Fusion : `Reunion` + `OrganiseReunion`.*
17. **`TraitePoste`**(`<u>#IdReunion, #IdPoste</u>`)
18. **`ParticipeReunion`**(`<u>#IdReunion, #IdPersonne</u>`, `EstPresent`, `QualiteAudition`)
19. **`Rapport`**(`<u>IdRapport</u>`, `DateRedaction`, `Conclusion`, `EstAvisNegatif`, `Commentaire`, `#IdCandidature`, `#IdRapporteur`, `#IdPresentateur`)  
    *Fusion : `Rapport` + `Evalue` + `RedigePar` + `PresentePar`. Clé candidate : `(IdCandidature, IdRapporteur)` (un rapporteur ne peut pas rédiger 2 rapports pour la même candidature).*
20. **`TourVote`**(`<u>IdTourVote</u>`, `RangVise`, `NumeroTour`, `#IdPoste`, `#IdReunion`)  
    *Fusion : `TourVote` + `PorteSurPoste` + `SeDerouleLorsDe`. Clé candidate : `(IdPoste, RangVise, NumeroTour)`.*
21. **`ObtientVoix`**(`<u>#IdTourVote, #IdCandidature</u>`, `NbVoix`)

---

## Étape 4 — Dépendances fonctionnelles principales et vérification de normalisation

En appliquant les définitions des slides 129–131 et 139–142 (`Cours124-142.pdf`) :
- Dans chaque relation, **tous les attributs non-clés dépendent fonctionnellement de façon élémentaire et directe de la clé primaire** (aucune dépendance partielle, aucune dépendance transitive) :
  - Ex. `Personne` : `IdPersonne → Nom, Prenom, Email, CorpsActuel, IdUniversite` (et `Email → IdPersonne`).
  - Ex. `CSE` : `IdCSE → CodeCSE, DateCreation, IdUniversite, NumSectionCNU` (et `(IdUniversite, NumSectionCNU) → IdCSE`).
  - Ex. `Poste` : `IdPoste → ReferencePoste, TypePoste, AnneeRecrutement, ProfilPoste, IdMandat`. Comme `IdCSE` n'est **pas** dupliqué dans `Poste` (suite à l'audit), la dépendance transitive `IdPoste → IdMandat → IdCSE` est éliminée : la relation est en **3FN / BCNF**.
  - Ex. `Siege` : `(IdMandat, IdPersonne) → StatutMembre, College, RoleBureau` (dépendance élémentaire : ni `IdMandat` seul ni `IdPersonne` seul ne détermine le statut ou le rôle au bureau).
  - Ex. `Supplee` : `(IdMandat, IdTitulaire) → IdSuppleant` et `(IdMandat, IdSuppleant) → IdTitulaire` (deux clés candidates, relation en **BCNF**).
  - Ex. `Rapport` : `IdRapport → DateRedaction, Conclusion, EstAvisNegatif, Commentaire, IdCandidature, IdRapporteur, IdPresentateur` et `(IdCandidature, IdRapporteur) → IdRapport`.
  - Ex. `ObtientVoix` : `(IdTourVote, IdCandidature) → NbVoix` (élémentaire et directe).

Toutes les 21 relations respectent la **3e Forme Normale (3FN)** et la **Forme Normale de Boyce-Codd (BCNF)**.
