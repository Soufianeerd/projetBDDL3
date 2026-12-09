# Partie II — Audit complet du passage au modèle relationnel et de la normalisation

**Références exactes du cours (`Documentation/Cours/Cours124-142.pdf`, Pr K. Smaïli) :**
- **Slides 124–128** : Définitions ensemblistes (domaine, produit cartésien, relation, attribut, tuple/$n$-uplet, schéma, extension, degré, cardinal).
- **Slides 129–130** : Dépendances fonctionnelles ($X \to Y$).
- **Slide 131** : Notion de **clé minimale** d'une relation ($X \to A_1, \dots, A_n$ et $\nexists Y \subset X,\; Y \to A_1, \dots, A_n$).
- **Slide 132** : **Étape 1 — Transformation brute** : chaque entité devient une relation (`NomEntité(Identifiant, attributs)`) et **chaque association devient d'abord une relation** (`NomAssociation(Identifiants_entités_participantes, attributs_propres)`).
- **Slides 133–134** : **Étape 2 & 3 — Simplification des relations** : (1) examen des clés pour vérifier qu'elles sont **minimales**, (2) **fusion des relations de même clé**.
- **Slide 135** : **Notion de synonyme** pour les associations réflexives / multi-rôles (ex. `EnfPère(NumEnf, NumPère)`).
- **Slides 136–137** : Application complète sur le schéma *Département* (sans sauter l'étape intermédiaire).
- **Slide 138** : Contraintes d'intégrité (dépendances et prédicats).
- **Slides 139–142** : Axiomes d'Armstrong (réflexivité, augmentation, transitivité + pseudo-transitivité, additivité, auto-détermination, décomposition) et DF élémentaire, canonique, directe.

> **Transparence académique :** les diapositives spécifiques aux formes normales (1FN à 5FN) figurent au plan du cours (`Cours1-39.pdf`, slide 2) mais ne sont pas incluses dans les extraits PDF fournis ; nous appliquons donc les définitions mathématiques standards de niveau L3 MIAGE sans jamais attribuer au professeur une formulation absente des PDF disponibles.

---

## 1. Étape 1 — Traduction relationnelle initiale (sans aucune omission : 16 entités + 26 associations = 42 relations brutes)

Conformément à la **slide 132** et à la **slide 136**, **toutes** les entités ET **toutes** les associations (y compris les `1:n` et `1:1`) sont d'abord traduites en relations distinctes. Les clés initiales sont soulignées (`<u>...</u>`).

### 1.1 Relations initiales issues des 16 entités

1. `Universite`(`<u>IdUniversite</u>`, `NomUniversite`, `Ville`)
2. `Discipline`(`<u>NumSectionCNU</u>`, `IntituleDiscipline`)
3. `Personne`(`<u>IdPersonne</u>`, `Nom`, `Prenom`, `Email`) *(zéro clé étrangère au niveau E/A ; grade historisé hors de `Personne`)*
4. `HistoriqueGrade`(`<u>IdHistoriqueGrade</u>`, `Corps`, `DateDebutGrade`, `DateFinGrade`)
5. `Diplome`(`<u>IdDiplome</u>`, `TypeDiplome`, `StatutDiplome`, `DateObtention`, `DateSoutenancePrevue`, `Etablissement`)
6. `Qualification`(`<u>IdQualification</u>`, `CorpsQualifie`, `DateDebut`, `DateFin`)
7. `Publication`(`<u>IdPublication</u>`, `Titre`, `TypeSupport`, `NomSupport`, `AnneeParution`, `EstInternationale`)
8. `Enseignement`(`<u>IdEnseignement</u>`, `IntituleCours`, `Niveau`, `VolumeHoraire`, `AnneeUniv`, `Etablissement`)
9. `ChargeAdministrative`(`<u>IdCharge</u>`, `IntituleCharge`, `AnneeDebut`, `AnneeFin`, `Etablissement`)
10. `CSE`(`<u>IdCSE</u>`, `CodeCSE`, `DateCreation`)
11. `Mandat`(`<u>IdMandat</u>`, `DateDebutMandat`, `DateFinMandat`)
12. `Poste`(`<u>IdPoste</u>`, `ReferencePoste`, `TypePoste`, `AnneeRecrutement`, `ProfilPoste`)
13. `Candidature`(`<u>IdCandidature</u>`, `DateDepot`, `AdmisAudition`, `ResultatAudition`, `RangClassement`, `DecisionCandidat`)
14. `Reunion`(`<u>IdReunion</u>`, `TypeReunion`, `DateReunion`, `AnneeSession`, `Lieu`)
15. `Rapport`(`<u>IdRapport</u>`, `DateRedaction`, `Conclusion`, `EstAvisNegatif`, `Commentaire`)
16. `TourVote`(`<u>IdTourVote</u>`, `RangVise`, `NumeroTour`)

### 1.2 Relations initiales issues des 26 associations (tous identifiants participants soulignés initialement)

| # | Association (E/A) | Traduction initiale brute (slide 132) | DF issue des cardinalités max `1` / règles | Clé minimale après simplification (slide 133) | Fusion / conservation (slide 133–137) |
|---:|---|---|---|---|---|
| 1 | `DetientGrade` `Personne(1,n)—(1,1)HistoriqueGrade` | `DetientGrade(<u>IdPersonne, IdHistoriqueGrade</u>)` | `IdHistoriqueGrade → IdPersonne` | `<u>IdHistoriqueGrade</u>` | **Fusion** dans `HistoriqueGrade` (`+#IdPersonne`) |
| 2 | `EstRattacheA` `Personne(0,1)—(0,n)Universite` | `EstRattacheA(<u>IdPersonne, IdUniversite</u>)` | `IdPersonne → IdUniversite` (au plus 1) | `<u>IdPersonne</u>` | **Fusion** dans `Personne` (`+#IdUniversite`, NULL autorisé) |
| 3 | `PossedeDiplome` `Personne(0,n)—(1,1)Diplome` | `PossedeDiplome(<u>IdPersonne, IdDiplome</u>)` | `IdDiplome → IdPersonne` | `<u>IdDiplome</u>` | **Fusion** dans `Diplome` (`+#IdPersonne`) |
| 4 | `ConcerneDisciplineDip` `Diplome(1,1)—(0,n)Discipline` | `ConcerneDisciplineDip(<u>IdDiplome, NumSectionCNU</u>)` | `IdDiplome → NumSectionCNU` | `<u>IdDiplome</u>` | **Fusion** dans `Diplome` (`+#NumSectionCNU`) |
| 5 | `ObtientQualif` `Personne(0,n)—(1,1)Qualification` | `ObtientQualif(<u>IdPersonne, IdQualification</u>)` | `IdQualification → IdPersonne` | `<u>IdQualification</u>` | **Fusion** dans `Qualification` (`+#IdPersonne`) |
| 6 | `QualifieDans` `Qualification(1,1)—(0,n)Discipline` | `QualifieDans(<u>IdQualification, NumSectionCNU</u>)` | `IdQualification → NumSectionCNU` | `<u>IdQualification</u>` | **Fusion** dans `Qualification` (`+#NumSectionCNU`) |
| 7 | `EstAuteur(OrdreAuteur)` `Personne(0,n)—(1,n)Publication` | `EstAuteur(<u>IdPersonne, IdPublication</u>, OrdreAuteur)` | `(IdPersonne, IdPublication) → OrdreAuteur` (aucune DF unitaire) | `<u>IdPersonne, IdPublication</u>` | **Conservée** (table associative $n:m$) |
| 8 | `AssureEnseignement` `Personne(0,n)—(1,1)Enseignement` | `AssureEnseignement(<u>IdPersonne, IdEnseignement</u>)` | `IdEnseignement → IdPersonne` | `<u>IdEnseignement</u>` | **Fusion** dans `Enseignement` (`+#IdPersonne`) |
| 9 | `AssumeCharge` `Personne(0,n)—(1,1)ChargeAdministrative` | `AssumeCharge(<u>IdPersonne, IdCharge</u>)` | `IdCharge → IdPersonne` | `<u>IdCharge</u>` | **Fusion** dans `ChargeAdministrative` (`+#IdPersonne`) |
| 10 | `ReleveDe` `CSE(1,1)—(0,n)Universite` | `ReleveDe(<u>IdCSE, IdUniversite</u>)` | `IdCSE → IdUniversite` | `<u>IdCSE</u>` | **Fusion** dans `CSE` (`+#IdUniversite`) |
| 11 | `CouvreDiscipline` `CSE(1,1)—(0,n)Discipline` | `CouvreDiscipline(<u>IdCSE, NumSectionCNU</u>)` | `IdCSE → NumSectionCNU` | `<u>IdCSE</u>` | **Fusion** dans `CSE` (`+#NumSectionCNU`) |
| 12 | `ADureeMandat` `Mandat(1,1)—(1,n)CSE` | `ADureeMandat(<u>IdMandat, IdCSE</u>)` | `IdMandat → IdCSE` | `<u>IdMandat</u>` | **Fusion** dans `Mandat` (`+#IdCSE`) |
| 13 | `Siege(StatutMembre, College, RoleBureau)` `Personne(0,n)—(24,n)Mandat` | `Siege(<u>IdMandat, IdPersonne</u>, StatutMembre, College, RoleBureau)` | `(IdMandat, IdPersonne) → StatutMembre, College, RoleBureau` | `<u>IdMandat, IdPersonne</u>` | **Conservée** (table associative $n:m$) |
| 14 | `Supplee` ternaire `Personne[Tit](0,n) — Personne[Sup](0,n) — Mandat(0,n)` | `Supplee(<u>IdMandat, IdTitulaire, IdSuppleant</u>)` *(synonymes slide 135)* | `(IdMandat, IdTitulaire) → IdSuppleant` et `(IdMandat, IdSuppleant) → IdTitulaire` | `<u>IdMandat, IdTitulaire</u>` *(2e clé candidate : `(IdMandat, IdSuppleant)`)* | **Conservée** (table associative ternaire simplifiée) |
| 15 | `ConcerneMandat` `Poste(1,1)—(0,n)Mandat` | `ConcerneMandat(<u>IdPoste, IdMandat</u>)` | `IdPoste → IdMandat` | `<u>IdPoste</u>` | **Fusion** dans `Poste` (`+#IdMandat`) |
| 16 | `Depose` `Personne(0,n)—(1,1)Candidature` | `Depose(<u>IdPersonne, IdCandidature</u>)` | `IdCandidature → IdPersonne` | `<u>IdCandidature</u>` | **Fusion** dans `Candidature` (`+#IdPersonne`) |
| 17 | `PostuleSur` `Candidature(1,1)—(0,n)Poste` | `PostuleSur(<u>IdCandidature, IdPoste</u>)` | `IdCandidature → IdPoste` | `<u>IdCandidature</u>` | **Fusion** dans `Candidature` (`+#IdPoste`) |
| 18 | `OrganiseReunion` `Reunion(1,1)—(0,n)Mandat` | `OrganiseReunion(<u>IdReunion, IdMandat</u>)` | `IdReunion → IdMandat` | `<u>IdReunion</u>` | **Fusion** dans `Reunion` (`+#IdMandat`) |
| 19 | `TraitePoste` `Reunion(1,n)—(1,3)Poste` | `TraitePoste(<u>IdReunion, IdPoste</u>)` | Aucune DF unitaire (relation toute-clé) | `<u>IdReunion, IdPoste</u>` | **Conservée** (table associative $n:m$ toute-clé) |
| 20 | `ParticipeReunion(EstPresent, QualiteAudition)` `Personne(0,n)—(1,n)Reunion` | `ParticipeReunion(<u>IdReunion, IdPersonne</u>, EstPresent, QualiteAudition)` | `(IdReunion, IdPersonne) → EstPresent, QualiteAudition` | `<u>IdReunion, IdPersonne</u>` | **Conservée** (table associative $n:m$) |
| 21 | `Evalue` `Rapport(1,1)—(2,2)Candidature` | `Evalue(<u>IdRapport, IdCandidature</u>)` | `IdRapport → IdCandidature` | `<u>IdRapport</u>` | **Fusion** dans `Rapport` (`+#IdCandidature`) |
| 22 | `RedigePar` `Rapport(1,1)—(0,n)Personne` | `RedigePar(<u>IdRapport, IdRapporteur</u>)` *(synonyme slide 135)* | `IdRapport → IdRapporteur` | `<u>IdRapport</u>` | **Fusion** dans `Rapport` (`+#IdRapporteur`) |
| 23 | `PresentePar` `Rapport(0,1)—(0,n)Personne` | `PresentePar(<u>IdRapport, IdPresentateur</u>)` *(synonyme slide 135)* | `IdRapport → IdPresentateur` (au plus 1) | `<u>IdRapport</u>` | **Fusion** dans `Rapport` (`+#IdPresentateur`, NULL autorisé) |
| 24 | `PorteSurPoste` `TourVote(1,1)—(0,n)Poste` | `PorteSurPoste(<u>IdTourVote, IdPoste</u>)` | `IdTourVote → IdPoste` | `<u>IdTourVote</u>` | **Fusion** dans `TourVote` (`+#IdPoste`) |
| 25 | `SeDerouleLorsDe` `TourVote(1,1)—(0,n)Reunion` | `SeDerouleLorsDe(<u>IdTourVote, IdReunion</u>)` | `IdTourVote → IdReunion` | `<u>IdTourVote</u>` | **Fusion** dans `TourVote` (`+#IdReunion`) |
| 26 | `ObtientVoix(NbVoix)` `Candidature(0,n)—(1,n)TourVote` | `ObtientVoix(<u>IdTourVote, IdCandidature</u>, NbVoix)` | `(IdTourVote, IdCandidature) → NbVoix` | `<u>IdTourVote, IdCandidature</u>` | **Conservée** (table associative $n:m$) |

**Bilan de la transformation :** $16$ entités $+ 26$ associations initiales $= 42$ relations brutes $\xrightarrow{\text{20 fusions sur même clé minimale}}$ **$16 + 6 = \mathbf{22}$ relations métier** (distinctes de la **23e table physique technique** `compte_utilisateur` dédiée à la sécurité `session_user` sous PostgreSQL 14).

---

## 2. Étude détaillée en 9 points des 8 relations critiques

Pour illustrer rigoureusement les 9 points exigés sur les cas les plus délicats du projet :

### 2.1 `Personne`
1. **Représentation conceptuelle initiale :** Entité `Personne` (`<u>IdPersonne</u>`, `Nom`, `Prenom`, `Email`) reliée à `Universite` via `EstRattacheA (0,1)—(0,n)` ; **aucun `CorpsActuel` ni aucune clé étrangère**.
2. **Traduction relationnelle initiale :** `Personne(<u>IdPersonne</u>, Nom, Prenom, Email)` et `EstRattacheA(<u>IdPersonne, IdUniversite</u>)`.
3. **Dépendances fonctionnelles :** `IdPersonne → Nom, Prenom, Email, IdUniversite` ; `Email → IdPersonne, Nom, Prenom, IdUniversite`.
4. **Clés candidates et clés minimales :** `IdPersonne` (surrogate) et `Email` (clé naturelle). Dans `EstRattacheA`, `IdPersonne → IdUniversite` réduit la clé minimale à `IdPersonne`.
5. **Simplification / fusion :** Fusion de `Personne` et `EstRattacheA` sur la clé commune `IdPersonne`.
6. **Représentation relationnelle finale :** `Personne(<u>IdPersonne</u>, Nom, Prenom, Email, #IdUniversite)`.
7. **Clés primaire et étrangères :** PK = `IdPersonne` ; FK = `#IdUniversite` $\to$ `Universite(IdUniversite)` (NULL autorisé car cardinalité `(0,1)`).
8. **Forme normale :** **BCNF** (les seuls déterminants de DF non triviales sont `IdPersonne` et `Email`, deux clés candidates).
9. **Contraintes d'intégrité SQL (`01_creation.sql`) :** `SERIAL PRIMARY KEY`, `NOT NULL` sur `nom`/`prenom`/`email`, `UNIQUE(email)`, `REFERENCES universite(id_universite)`.

### 2.2 `Candidature`
1. **Représentation conceptuelle initiale :** Entité `Candidature` (`<u>IdCandidature</u>`, `DateDepot`, `AdmisAudition`, `ResultatAudition`, `RangClassement`, `DecisionCandidat`) reliée par `Depose (1,1)—(0,n) Personne` et `PostuleSur (1,1)—(0,n) Poste`.
2. **Traduction relationnelle initiale :** `Candidature(<u>IdCandidature</u>, ...)`, `Depose(<u>IdPersonne, IdCandidature</u>)`, `PostuleSur(<u>IdCandidature, IdPoste</u>)`.
3. **Dépendances fonctionnelles :** `IdCandidature → tous les attributs` ; `(IdPersonne, IdPoste) → IdCandidature, tous les attributs` (une personne ne dépose qu'une candidature par poste) ; unicité partielle `(IdPoste, RangClassement)` si `RangClassement IS NOT NULL`.
4. **Clés candidates et clés minimales :** `IdCandidature` et `(IdPersonne, IdPoste)`. Les clés de `Depose` et `PostuleSur` se simplifient toutes deux en `IdCandidature`.
5. **Simplification / fusion :** Triple fusion sur la clé commune `IdCandidature` (`Candidature` + `Depose` + `PostuleSur`).
6. **Représentation relationnelle finale :** `Candidature(<u>IdCandidature</u>, DateDepot, AdmisAudition, ResultatAudition, RangClassement, DecisionCandidat, #IdPersonne, #IdPoste)`.
7. **Clés primaire et étrangères :** PK = `IdCandidature` ; FKs = `#IdPersonne` $\to$ `Personne`, `#IdPoste` $\to$ `Poste`.
8. **Forme normale :** **BCNF** (tout déterminant de DF non triviale est superclé).
9. **Contraintes d'intégrité SQL :** `UNIQUE(id_personne, id_poste)`, `chk_cand_rang (1..5)`, `chk_cand_decision`, index uniques partiels `uq_rang_par_poste` et `uq_affecte_par_poste`, trigger `trg_verif_candidature` (éligibilité diplôme/ATER/CNU, 2 rapporteurs avant présélection, cascade après refus) + `trg_conservation_candidature` (12 ans).

### 2.3 `EstAuteur`
1. **Représentation conceptuelle initiale :** Association $n:m$ `EstAuteur(OrdreAuteur)` entre `Personne (0,n)` et `Publication (1,n)`.
2. **Traduction relationnelle initiale :** `EstAuteur(<u>IdPersonne, IdPublication</u>, OrdreAuteur)`.
3. **Dépendances fonctionnelles :** `(IdPersonne, IdPublication) → OrdreAuteur` (élémentaire et directe : ni `IdPersonne` ni `IdPublication` seul ne détermine `OrdreAuteur`).
4. **Clés candidates et clés minimales :** `(IdPersonne, IdPublication)` est déjà minimale (aucun sous-ensemble propre ne détermine la relation).
5. **Simplification / fusion :** Aucune fusion possible (table associative conservée).
6. **Représentation relationnelle finale :** `EstAuteur(<u>#IdPersonne, #IdPublication</u>, OrdreAuteur)`.
7. **Clés primaire et étrangères :** PK composite = `(IdPersonne, IdPublication)` ; FKs = `#IdPersonne` $\to$ `Personne`, `#IdPublication` $\to$ `Publication`.
8. **Forme normale :** **BCNF** (unique déterminant = la clé primaire composite).
9. **Contraintes d'intégrité SQL :** `PRIMARY KEY (id_personne, id_publication)`, `chk_ordre_auteur (ordre_auteur >= 1)`, `DEFAULT 1`.

### 2.4 `Siege`
1. **Représentation conceptuelle initiale :** Association $n:m$ `Siege(StatutMembre, College, RoleBureau)` entre `Personne (0,n)` et `Mandat (24,n)`.
2. **Traduction relationnelle initiale :** `Siege(<u>IdMandat, IdPersonne</u>, StatutMembre, College, RoleBureau)`.
3. **Dépendances fonctionnelles :** `(IdMandat, IdPersonne) → StatutMembre, College, RoleBureau`. **Point clé :** `College` dépend bien du couple `(IdMandat, IdPersonne)` et **non** de `IdPersonne` seul, car un `MC` (`MC_CR`) peut être promu `PR` (`PR_DR`) entre deux mandats sur 12 ans !
4. **Clés candidates et clés minimales :** `(IdMandat, IdPersonne)` est minimale (une personne siège au plus une fois par mandat).
5. **Simplification / fusion :** Aucune fusion possible (table associative conservée).
6. **Représentation relationnelle finale :** `Siege(<u>#IdMandat, #IdPersonne</u>, StatutMembre, College, RoleBureau)`.
7. **Clés primaire et étrangères :** PK composite = `(IdMandat, IdPersonne)` ; FKs = `#IdMandat` $\to$ `Mandat`, `#IdPersonne` $\to$ `Personne`.
8. **Forme normale :** **BCNF** (aucune DF partielle ni transitive).
9. **Contraintes d'intégrité SQL :** `chk_siege_statut`, `chk_siege_college`, `chk_siege_bureau`, `chk_bureau_titulaire`, index partiel `uq_bureau_role_par_mandat`, triggers `trg_verif_siege` (parité 12/12, cohérence grade/collège/bureau, non 100 % DR/CR) + `trg_conservation_siege` (12 ans) + `fn_verifier_mandat_complet`.

### 2.5 `Supplee`
1. **Représentation conceptuelle initiale :** Association **ternaire à rôles explicites** `Supplee` reliant `Personne [Titulaire] (0,n)`, `Personne [Suppleant] (0,n)` et `Mandat (0,n)` (combine slide 73 et slides 79–80).
2. **Traduction relationnelle initiale (avec synonymes slide 135) :** `Supplee(<u>IdMandat, IdTitulaire, IdSuppleant</u>)`.
3. **Dépendances fonctionnelles :** Pour un mandat donné, un titulaire a au plus un suppléant et un suppléant remplace au plus un titulaire : `(IdMandat, IdTitulaire) → IdSuppleant` et `(IdMandat, IdSuppleant) → IdTitulaire`.
4. **Clés candidates et clés minimales :** La clé initiale à 3 attributs **n'est pas minimale** ! Simplification en **2 clés candidates minimales** : `(IdMandat, IdTitulaire)` (choisie comme PK) et `(IdMandat, IdSuppleant)` (`UNIQUE`).
5. **Simplification / fusion :** Conservation de la table associative ternaire avec clé primaire simplifiée à 2 colonnes (ne peut fusionner dans `Siege` sans créer de `NULL` pour tous les titulaires sans suppléant et les suppléants eux-mêmes).
6. **Représentation relationnelle finale :** `Supplee(<u>#IdMandat, #IdTitulaire</u>, #IdSuppleant)`.
7. **Clés primaire et étrangères :** PK = `(IdMandat, IdTitulaire)` ; **2 clés étrangères composites** `(IdMandat, IdTitulaire)` et `(IdMandat, IdSuppleant)` $\to$ `Siege(IdMandat, IdPersonne)` (garantissant déclarativement que les deux siègent bien sur ce mandat !).
8. **Forme normale :** **BCNF** (les deux déterminants sont clés candidates).
9. **Contraintes d'intégrité SQL :** `PRIMARY KEY (id_mandat, id_titulaire)`, `UNIQUE (id_mandat, id_suppleant)`, `chk_supplee_distincts (id_titulaire <> id_suppleant)`, FKs composites vers `siege`, trigger `trg_verif_supplee` (statuts Titulaire/Suppleant et même collège).

### 2.6 `Mandat`
1. **Représentation conceptuelle initiale :** Entité `Mandat` (`<u>IdMandat</u>`, `DateDebutMandat`, `DateFinMandat`) reliée à `CSE` via `ADureeMandat (1,1)—(1,n)`.
2. **Traduction relationnelle initiale :** `Mandat(<u>IdMandat</u>, DateDebutMandat, DateFinMandat)` et `ADureeMandat(<u>IdMandat, IdCSE</u>)`.
3. **Dépendances fonctionnelles :** `IdMandat → DateDebutMandat, DateFinMandat, IdCSE` ; `(IdCSE, DateDebutMandat) → IdMandat, DateFinMandat` ; **ET DF réglementaire dérivée (RG-09) :** `DateDebutMandat → DateFinMandat` (`DateFinMandat = DateDebutMandat + 4 ans`).
4. **Clés candidates et clés minimales :** `IdMandat` et `(IdCSE, DateDebutMandat)`. `ADureeMandat` se simplifie en clé `IdMandat`.
5. **Simplification / fusion :** Fusion de `Mandat` et `ADureeMandat` sur `IdMandat`.
6. **Représentation relationnelle finale :** `Mandat(<u>IdMandat</u>, DateDebutMandat, DateFinMandat, #IdCSE)`.
7. **Clés primaire et étrangères :** PK = `IdMandat` ; FK = `#IdCSE` $\to$ `CSE(IdCSE)`.
8. **Forme normale :** **Strictement 1FN\*** *(dénormalisation intentionnelle contrôlée)* ! Pourquoi ? Parce que `DateDebutMandat → DateFinMandat` est une **dépendance partielle** d'un attribut non-clé vis-à-vis d'une partie stricte de la clé candidate composite `(IdCSE, DateDebutMandat)` (ce qui viole la 2FN). **Justification :** `DateFinMandat` est conservée pour les requêtes d'intervalle `CURRENT_DATE BETWEEN date_debut_mandat AND date_fin_mandat`, et toute anomalie est impossible grâce à `chk_mandat_4ans`. Calculée à la volée, `Mandat` serait immédiatement en **BCNF**.
9. **Contraintes d'intégrité SQL :** `UNIQUE(id_cse, date_debut_mandat)`, `chk_mandat_4ans`, `trg_conservation_mandat` (12 ans), `fn_verifier_mandat_complet`.

### 2.7 `TourVote`
1. **Représentation conceptuelle initiale :** Entité `TourVote` (`<u>IdTourVote</u>`, `RangVise`, `NumeroTour`) reliée à `Poste` via `PorteSurPoste (1,1)—(0,n)` et à `Reunion` via `SeDerouleLorsDe (1,1)—(0,n)`.
2. **Traduction relationnelle initiale :** `TourVote(<u>IdTourVote</u>, RangVise, NumeroTour)`, `PorteSurPoste(<u>IdTourVote, IdPoste</u>)`, `SeDerouleLorsDe(<u>IdTourVote, IdReunion</u>)`.
3. **Dépendances fonctionnelles :** `IdTourVote → tous` ; `(IdPoste, RangVise, NumeroTour) → IdTourVote, IdReunion` ; **ET** sous la règle « au plus une réunion `SelectionClassement` par poste » (enforcée par `trg_verif_traite_poste`) : `IdPoste → IdReunion`.
4. **Clés candidates et clés minimales :** `IdTourVote` et `(IdPoste, RangVise, NumeroTour)`. Les deux associations se simplifient en clé `IdTourVote`.
5. **Simplification / fusion :** Triple fusion sur `IdTourVote` (`TourVote` + `PorteSurPoste` + `SeDerouleLorsDe`).
6. **Représentation relationnelle finale :** `TourVote(<u>IdTourVote</u>, RangVise, NumeroTour, #IdPoste, #IdReunion)`.
7. **Clés primaire et étrangères :** PK = `IdTourVote` ; FKs = `#IdPoste` $\to$ `Poste`, `#IdReunion` $\to$ `Reunion`.
8. **Forme normale :** **Strictement 1FN\*** sous la règle d'une seule réunion de classement par poste *(car `IdPoste → IdReunion` est une DF partielle sur la clé candidate composite `(IdPoste, RangVise, NumeroTour)`)* — et **BCNF** si plusieurs séances de classement exceptionnelles sont autorisées ou si `#IdReunion` est retrouvé par jointure via `TraitePoste`. **Justification :** `#IdReunion` est conservée comme FK explicite d'audit vers la réunion et verrouillée contre toute anomalie par `trg_verif_tour_vote`.
9. **Contraintes d'intégrité SQL :** `UNIQUE(id_poste, rang_vise, numero_tour)`, `chk_vote_rang (1..5)`, `chk_vote_tour (>= 1)`, `trg_verif_tour_vote` (réunion `SelectionClassement`, lien `traite_poste`, 3 réunions obligatoires), `trg_conservation_tour_vote` (12 ans).

### 2.8 `ObtientVoix`
1. **Représentation conceptuelle initiale :** Association $n:m$ `ObtientVoix(NbVoix)` entre `TourVote (1,n)` et `Candidature (0,n)`.
2. **Traduction relationnelle initiale :** `ObtientVoix(<u>IdTourVote, IdCandidature</u>, NbVoix)`.
3. **Dépendances fonctionnelles :** `(IdTourVote, IdCandidature) → NbVoix` (élémentaire et directe : un score dépend à la fois du tour de vote et du candidat).
4. **Clés candidates et clés minimales :** `(IdTourVote, IdCandidature)` est minimale.
5. **Simplification / fusion :** Aucune fusion possible (table associative conservée).
6. **Représentation relationnelle finale :** `ObtientVoix(<u>#IdTourVote, #IdCandidature</u>, NbVoix)`.
7. **Clés primaire et étrangères :** PK composite = `(IdTourVote, IdCandidature)` ; FKs = `#IdTourVote` $\to$ `TourVote`, `#IdCandidature` $\to$ `Candidature`.
8. **Forme normale :** **BCNF** (unique déterminant = clé primaire composite).
9. **Contraintes d'intégrité SQL :** `PRIMARY KEY (id_tour_vote, id_candidature)`, `chk_voix_positif (nb_voix >= 0)`, `trg_verif_obtient_voix` (même poste, candidat admis à l'audition, plafond 12 voix pour `PR` et 24 pour `MC`/`ATER`), `trg_conservation_obtient_voix` (12 ans), confidentialité président via `v_mes_votes_president`.

---

## 3. Schéma relationnel final et audit exhaustif de normalisation (22 relations métier + 1 table technique)

Clés primaires soulignées (`<u>...</u>`), clés étrangères précédées de `#`.

| # | Relation finale | Clé(s) candidate(s) | DF non triviales (hors PK $\to$ tout) | Forme normale | Contraintes SQL clés (`01` / `02`) |
|---:|---|---|---|---|---|
| 1 | `Universite(<u>IdUniversite</u>, NomUniversite, Ville)` | `IdUniversite`, `NomUniversite` | `NomUniversite → IdUniversite, Ville` | **BCNF** | `PK`, `UNIQUE(nom_universite)` |
| 2 | `Discipline(<u>NumSectionCNU</u>, IntituleDiscipline)` | `NumSectionCNU`, `IntituleDiscipline` | `IntituleDiscipline → NumSectionCNU` | **BCNF** | `PK`, `chk_cnu_positif (1..99)`, `UNIQUE(intitule_discipline)` |
| 3 | `Personne(<u>IdPersonne</u>, Nom, Prenom, Email, #IdUniversite)` | `IdPersonne`, `Email` | `Email → tous` | **BCNF** | `PK`, `UNIQUE(email)`, `FK universite` |
| 4 | `HistoriqueGrade(<u>IdHistoriqueGrade</u>, Corps, DateDebutGrade, DateFinGrade, #IdPersonne)` | `IdHistoriqueGrade`, `(IdPersonne, DateDebutGrade)` | `(IdPersonne, DateDebutGrade) → tous` | **BCNF** | `UNIQUE(id_personne, date_debut_grade)`, `uq_grade_actif_par_personne`, `trg_verif_historique_grade` |
| 5 | `Diplome(<u>IdDiplome</u>, TypeDiplome, StatutDiplome, DateObtention, DateSoutenancePrevue, Etablissement, #IdPersonne, #NumSectionCNU)` | `IdDiplome` | Aucune entre non-clés | **BCNF** | `chk_diplome_type`, `chk_diplome_statut`, `chk_diplome_dates`, 2 FKs |
| 6 | `Qualification(<u>IdQualification</u>, CorpsQualifie, DateDebut, DateFin, #IdPersonne, #NumSectionCNU)` | `IdQualification` | `DateDebut → DateFin` (+4 ans, transitive) | **2FN\*** *(BCNF si `DateFin` calculée)* | `chk_qualif_corps`, `chk_qualif_4ans`, 2 FKs |
| 7 | `Publication(<u>IdPublication</u>, Titre, TypeSupport, NomSupport, AnneeParution, EstInternationale)` | `IdPublication` | Aucune entre non-clés | **BCNF** | `chk_pub_support`, `chk_pub_annee` |
| 8 | `EstAuteur(<u>#IdPersonne, #IdPublication</u>, OrdreAuteur)` | `(IdPersonne, IdPublication)` | `(IdPersonne, IdPublication) → OrdreAuteur` | **BCNF** | `PK composite`, `chk_ordre_auteur`, 2 FKs |
| 9 | `Enseignement(<u>IdEnseignement</u>, IntituleCours, Niveau, VolumeHoraire, AnneeUniv, Etablissement, #IdPersonne)` | `IdEnseignement` | Aucune entre non-clés | **BCNF** | `chk_ens_heures (> 0)`, `FK personne` |
| 10 | `ChargeAdministrative(<u>IdCharge</u>, IntituleCharge, AnneeDebut, AnneeFin, Etablissement, #IdPersonne)` | `IdCharge` | Aucune entre non-clés | **BCNF** | `chk_charge_annees`, `FK personne` |
| 11 | `CSE(<u>IdCSE</u>, CodeCSE, DateCreation, #IdUniversite, #NumSectionCNU)` | `IdCSE`, `CodeCSE`, `(IdUniversite, NumSectionCNU)` | `CodeCSE → tous` ; `(IdUniversite, NumSectionCNU) → tous` | **BCNF** | `UNIQUE(code_cse)`, `UNIQUE(id_universite, num_section_cnu)`, 2 FKs |
| 12 | `Mandat(<u>IdMandat</u>, DateDebutMandat, DateFinMandat, #IdCSE)` | `IdMandat`, `(IdCSE, DateDebutMandat)` | `DateDebutMandat → DateFinMandat` (DF partielle sur CK composite) | **1FN\*** *(BCNF si `DateFinMandat` calculée)* | `UNIQUE(id_cse, date_debut_mandat)`, `chk_mandat_4ans`, `trg_conservation_mandat` |
| 13 | `Siege(<u>#IdMandat, #IdPersonne</u>, StatutMembre, College, RoleBureau)` | `(IdMandat, IdPersonne)` | Couple $\to$ `StatutMembre, College, RoleBureau` | **BCNF** | `PK composite`, 4 `CHECK`, `uq_bureau_role_par_mandat`, `trg_verif_siege`, `trg_conservation_siege` |
| 14 | `Supplee(<u>#IdMandat, #IdTitulaire</u>, #IdSuppleant)` | `(IdMandat, IdTitulaire)`, `(IdMandat, IdSuppleant)` | Bijection par mandat entre les deux CKs | **BCNF** | `PK`, `UNIQUE`, 2 FKs composites vers `siege`, `chk_supplee_distincts`, `trg_verif_supplee` |
| 15 | `Poste(<u>IdPoste</u>, ReferencePoste, TypePoste, AnneeRecrutement, ProfilPoste, #IdMandat)` | `IdPoste`, `ReferencePoste` | `ReferencePoste → tous` (pas de `#IdCSE`) | **BCNF** | `UNIQUE(reference_poste)`, `chk_poste_type`, `chk_poste_annee`, `trg_verif_poste_mandat`, `trg_conservation_poste` |
| 16 | `Candidature(<u>IdCandidature</u>, DateDepot, AdmisAudition, ResultatAudition, RangClassement, DecisionCandidat, #IdPersonne, #IdPoste)` | `IdCandidature`, `(IdPersonne, IdPoste)` | `(IdPersonne, IdPoste) → tous` | **BCNF** | `UNIQUE(id_personne, id_poste)`, `uq_rang_par_poste`, `uq_affecte_par_poste`, `trg_verif_candidature`, `trg_conservation_candidature` |
| 17 | `Reunion(<u>IdReunion</u>, TypeReunion, DateReunion, AnneeSession, Lieu, #IdMandat)` | `IdReunion` | `DateReunion → AnneeSession` (transitive) | **2FN\*** *(BCNF si `AnneeSession` calculée)* | `chk_reunion_type`, `trg_verif_reunion_mandat`, `trg_conservation_reunion` |
| 18 | `TraitePoste(<u>#IdReunion, #IdPoste</u>)` | `(IdReunion, IdPoste)` | Aucune (toute-clé) | **BCNF** | `PK composite`, `trg_verif_traite_poste` (ordre chronologique) |
| 19 | `ParticipeReunion(<u>#IdReunion, #IdPersonne</u>, EstPresent, QualiteAudition)` | `(IdReunion, IdPersonne)` | Couple $\to$ `EstPresent, QualiteAudition` | **BCNF** | `PK composite`, `chk_participe_qualite`, `trg_verif_participe_reunion` |
| 20 | `Rapport(<u>IdRapport</u>, DateRedaction, Conclusion, EstAvisNegatif, Commentaire, #IdCandidature, #IdRapporteur, #IdPresentateur)` | `IdRapport`, `(IdCandidature, IdRapporteur)` | `(IdCandidature, IdRapporteur) → tous` | **BCNF** | `UNIQUE(id_candidature, id_rapporteur)`, `chk_rapport_*`, `trg_verif_rapport`, `trg_maj_elimination_preselection`, `trg_conservation_rapport` |
| 21 | `TourVote(<u>IdTourVote</u>, RangVise, NumeroTour, #IdPoste, #IdReunion)` | `IdTourVote`, `(IdPoste, RangVise, NumeroTour)` | `IdPoste → IdReunion` (DF partielle sous 1 seule réunion de classement/poste) | **1FN\*** *(BCNF si `#IdReunion` dérivé ou multi-séances)* | `UNIQUE(id_poste, rang_vise, numero_tour)`, `chk_vote_*`, `trg_verif_tour_vote`, `trg_conservation_tour_vote` |
| 22 | `ObtientVoix(<u>#IdTourVote, #IdCandidature</u>, NbVoix)` | `(IdTourVote, IdCandidature)` | Couple $\to$ `NbVoix` | **BCNF** | `PK composite`, `chk_voix_positif`, `trg_verif_obtient_voix`, `trg_conservation_obtient_voix` |

### Distinction stricte avec la 23e table physique technique (`compte_utilisateur`)
- **`compte_utilisateur`**(`<u>nom_compte_pg</u>`, `#id_personne`) — créée dans `02_contraintes.sql`, accessible uniquement au DBA (`REVOKE ALL FROM PUBLIC`), avec `UNIQUE(id_personne)` et `FK` vers `personne(id_personne)` (en **BCNF**).
- Elle ne modélise pas un concept métier du domaine CSE, mais relie de manière infalsifiable un compte de connexion PostgreSQL (`session_user`) à une `Personne` pour les vues `SECURITY BARRIER` (`v_mes_rapports_candidat`, `v_mes_rapports_membre_cse`, `v_mes_votes_president`).

> **Bilan mathématique exact et cohérent sur tout le dépôt (Rapport, Slides, SQL) :**
> - **18 relations métier** sont strictement en **BCNF**.
> - **2 relations métier** (`Qualification`, `Reunion`) sont strictement en **2FN\*** (clé mono-attribut + colonne temporelle dérivée créant une DF transitive, verrouillée par `CHECK`/trigger ; BCNF si calculée).
> - **2 relations métier** (`Mandat`, `TourVote`) sont strictement en **1FN\*** (DF partielle sur une clé candidate composite : `DateDebutMandat → DateFinMandat` et `IdPoste → IdReunion`, verrouillées par `chk_mandat_4ans` et `trg_verif_tour_vote` ; BCNF si dérivées).
> - **+ 1 table physique technique** (`compte_utilisateur`) = **23 tables physiques PostgreSQL 14**.
