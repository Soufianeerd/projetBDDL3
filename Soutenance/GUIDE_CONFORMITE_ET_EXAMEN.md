# Guide complet de conformité académique, d'examen écrit (FR) et de soutenance orale (EN)

> **Cours de référence vérifiés (Pr Kamel Smaïli — IDMC, Université de Lorraine) :**
> - `Documentation/Cours/Cours1-39.pdf` (slides 16–39 / 215 : B-arbres, convention $2n$ clés / $2n+1$ sous-arbres, division après débordement, consolidation, `struct Page` C++).
> - `Documentation/Cours/Cours67-84.pdf` (slides 67–84 / 215 : Modèle Entité-Association, entités rectangulaires, identifiants soulignés, associations ovales avec attributs propres, cardinalités `min,max`, rôles réflexifs, ternaires, associations multiples).
> - `Documentation/Cours/Cours124-142.pdf` (slides 124–142 / 215 : Modèle relationnel, dépendances fonctionnelles, clés minimales, passage E/A $\to$ relationnel en 3 étapes sans sauter les relations intermédiaires, synonymes, contraintes d'intégrité, axiomes d'Armstrong, DF élémentaire/canonique/directe).
> - `Documentation/Examens/ExamBDD2012.pdf` (Annale officielle L3 MIAGE 2011–2012, 2h30).
> - **Règle de transparence :** aucune règle de cours n'a été inventée. Les diapositives sur les formes normales (1FN–5FN) étant absentes des extraits PDF fournis (bien que citées au plan du cours), les définitions de normalisation utilisées sont les définitions mathématiques standards de L3 MIAGE.

---

## 1. Explication pédagogique complète de la Page 31 du rapport

> **Attention cruciale pour la soutenance (décalage entre numéro PDF et numéro imprimé) :**
> Dans `Rapport/main.pdf`, la page de garde (page PDF 1) n'est pas numérotée et le compteur `\setcounter{page}{1}` démarre à la Table des Matières (page PDF 2). Par conséquent, **chaque page PDF $k$ porte le numéro imprimé $k - 1$**. Il faut donc maîtriser les deux pages concernées :

### A. Page PDF 31 — Numéro imprimé : **page 30** (Figures 15 et 16)
- **Contenu exact :**
  - **Figure 15 (*Partial E/R view 4*) :** candidatures (`Candidature`), double circuit des rapports (`RedigePar (1,1)` pour le rapporteur rédacteur obligatoire et `PresentePar (0,1)` pour le suppléant présentateur facultatif), évaluation par exactement 2 rapports (`Evalue (1,1)—(2,2)`), et réunions de présélection/audition (`Reunion`, `ParticipeReunion(EstPresent, Qualite)`, `TraitePoste (1,n)—(1,3)`).
  - **Figure 16 (*Partial E/R view 5*) :** tours de vote lors de la 3e réunion (`Reunion [SelectionClassement] (0,n) — SeDerouleLorsDe — (1,1) TourVote`), rattachement au poste (`TourVote (1,1) — PorteSurPoste — (0,n) Poste`), décompte des voix (`TourVote (1,n) — ObtientVoix(NbVoix) — (0,n) Candidature`), et rattachement candidature–poste (`Candidature (1,1) — PostuleSur — (0,n) Poste`).
- **Erreur réelle détectée et corrigée lors de l'audit :** sur la version du commit `6ab0cd2`, la Figure 16 reliait directement `Poste` et `Candidature` par un trait nu sans l'ovale `PostuleSur` et sans la cardinalité `0,n` côté `Poste` (violation directe de `Cours67-84.pdf`, slides 71–76). L'ovale `PostuleSur` et la cardinalité `0,n` ont été rétablis.
- **Comment l'expliquer à l'oral (English) :**
  > *"Figures 15 and 16 break down the recruitment workflow into two readable conceptual sub-views. Figure 15 shows how a single `Personne` entity plays multiple roles without duplication: submitting applications (`Depose`), authoring mandatory reports (`RedigePar`), optionally presenting an absent reviewer's report (`PresentePar`), and attending meetings (`ParticipeReunion`). Figure 16 zooms in on the third meeting (`SelectionClassement`): each ballot round (`TourVote`) concerns one position (`PorteSurPoste`) and records each candidate's vote tally inside the many-to-many relationship `ObtientVoix(NbVoix)`."*

### B. Page imprimée 31 — Page PDF **32** (Figure 17, orientation paysage)
- **Contenu exact :** **Figure 17** — Schéma Entité-Association complet de la base CSE (`Rapport/figures/schema_ea.pdf`), en orientation paysage : **16 entités rectangulaires** (identifiants soulignés, **zéro clé étrangère**), **26 associations ovales** (attributs propres à l'intérieur des ovales), cardinalités `(min,max)` sur chaque patte, et rôles explicites (`Titular`/`Substitute`) sur la ternaire `Supplee`.
- **Plan de lecture en 4 zones (pour guider le jury en 30 secondes) :**
  1. **À gauche (CV & éligibilité) :** `Enseignement`, `ChargeAdministrative`, `Publication` (`EstAuteur`), `Diplome`, `Qualification`, `Discipline` — tous reliés à l'entité centrale `Personne` (aucune duplication d'identité).
  2. **Au centre-bas (Gouvernance CSE) :** `Universite` + `Discipline` $\to$ `CSE` $\to$ `Mandat` (4 ans) $\leftrightarrow$ `Personne` via `Siege (24,n)` et la ternaire `Supplee` (`Titular`/`Substitute`).
  3. **Au centre-haut (Évaluation & réunions) :** `HistoriqueGrade` (traçabilité 12 ans), `Rapport` (`RedigePar`/`PresentePar`), `Reunion` (`OrganiseReunion`, `ParticipeReunion`, `TraitePoste`).
  4. **À droite (Recrutement & vote) :** `Poste`, `Candidature`, `TourVote`, `ObtientVoix(NbVoix)`.
- **Note complémentaire (Page PDF 33 / page imprimée 32 — Figure 18) :** présente côte à côte la traduction E/A $\to$ relationnel (méthode en 3 étapes du cours : création des relations initiales, simplification des clés minimales, fusion sur même clé). Un chevauchement d'étiquettes de flèches a également été corrigé lors de cet audit.

---

## 2. Audit de modélisation conceptuelle E/A (`Cours67-84.pdf`, slides 67–84)

### 2.1 Définitions exactes du cours à mémoriser
- **Univers du discours (slide 67) :** ensemble des objets réels ou abstraits (entités) utilisés pour représenter le système $\to$ modèle + base d'information.
- **Entité (slide 68) :** objet abstrait ou concret dans l'univers du discours. **Type-entité :** ensemble d'entités définies par un même ensemble de types-propriétés et jouant un rôle identique dans le SI. **Occurrence :** élément individualisé d'un type-entité.
- **Attribut / Propriété (slide 74) :** donnée élémentaire perçue sur une entité ou une association.
- **Identifiant (slides 74, 76) :** attribut particulier (souligné dans le rectangle) tel qu'à une valeur d'identifiant correspond **au plus une** entité du type. *(Règle absolue : zéro clé étrangère dans une entité E/A !)*
- **Dimension d'une relation (slide 70) :** nombre d'entités concernées par une occurrence (dim. 1 = réflexive, dim. 2 = binaire, dim. 3 = ternaire).
- **Cardinalités `(a,b)` — `(c,d)` (slide 71) :** sur `A — (a,b) — (R) — (c,d) — B`, à une occurrence de `A` on associe au minimum `a` et au maximum `b` occurrences de `B`.
- **Rôles (slides 72–73) :** obligatoires sur les associations réflexives (ex. `Personne` — `Marié` avec `Est marié à` / `Est le mari de`).
- **Associations multiples (slides 81–84) :** autorisées entre deux mêmes entités (ex. `Vend`/`Achète`, `Posséder`/`Louer`/`Habiter` ; chez nous : `RedigePar`/`PresentePar`).

### 2.2 Audit des 16 entités : requis, optionnel ou hypothèse explicite

| # | Entité | Identifiant | Statut | Justification vis-à-vis de l'énoncé |
|---:|---|---|---|---|
| 1 | `Personne` | `IdPersonne` | **Requis** | Identité unique sans duplication (RG-01, RG-02, RG-03). |
| 2 | `HistoriqueGrade` | `IdHistoriqueGrade` | **Hypothèse forte / Requis sur 12 ans** | L'énoncé exige 12 ans d'historique et des requêtes sur les `MC` candidats : sans historisation, une promotion `MC → PR` écrase le grade passé. |
| 3 | `Universite` | `IdUniversite` | **Requis** | Rattachement des CSE et des personnes, détermination automatique des membres extérieurs (RG-04, RG-09, requêtes `a,b,d,e,f,g`). |
| 4 | `Discipline` | `NumSectionCNU` | **Requis** | Identifiée par le numéro de section CNU (RG-05). |
| 5 | `Diplome` | `IdDiplome` | **Requis** | Conditions de diplôme `ATER` (doctorat en cours + date soutenance prévue), `MC` (doctorat), `PR` (HDR) liées à la discipline (RG-07). |
| 6 | `Qualification` | `IdQualification` | **Requis** | Qualification CNU valable 4 ans par section CNU (RG-06). |
| 7 | `Publication` | `IdPublication` | **Requis** | Publications internationales revues/congrès (RG-08, requête `c`). |
| 8 | `Enseignement` | `IdEnseignement` | **Requis** | Enseignements du dossier/CV (RG-08). |
| 9 | `ChargeAdministrative` | `IdCharge` | **Requis** | Charges administratives du dossier/CV (RG-08). |
| 10 | `CSE` | `IdCSE` | **Requis** | Commission de spécialistes d'une université pour une section CNU (RG-09). |
| 11 | `Mandat` | `IdMandat` | **Requis** | Une CSE est élue pour 4 ans et la base conserve 12 ans (= plusieurs mandats successifs par CSE, RG-09, RG-19). |
| 12 | `Poste` | `IdPoste` | **Requis** | Postes `ATER`, `MC`, `PR` ouverts au recrutement (RG-14). |
| 13 | `Candidature` | `IdCandidature` | **Requis** | Dépôt, présélection, audition, classement 1..5, décision/cascade (RG-16, RG-17, RG-18). |
| 14 | `Rapport` | `IdRapport` | **Requis** | Deux rapports par candidature, conclusion, avis négatif, confidentialité (RG-16, RG-20). |
| 15 | `Reunion` | `IdReunion` | **Requis** | Les 3 réunions (`Preselection`, `Audition`, `SelectionClassement`, RG-14). |
| 16 | `TourVote` | `IdTourVote` | **Requis** | Conservation des voix de chaque candidat à chaque tour de vote pour les rangs 1..5 (RG-18, RG-19). |

### 2.3 Audit des 26 associations (dont points d'attention)
- **Toutes conformes à `Cours67-84.pdf`** : 20 associations `1:n` (une branche max `1`), 5 associations binaires `n:m` (`EstAuteur`, `Siege`, `TraitePoste`, `ParticipeReunion`, `ObtientVoix`), 1 association **ternaire à rôles explicites** (`Supplee` : `Personne [Titular]`, `Personne [Substitute]`, `Mandat`).
- **Nuances assumées à savoir défendre à l'oral :**
  1. **`Candidature (2,2) — Evalue — (1,1) Rapport` :** exprime l'**invariant statutaire final** de présélection (RG-16 : 2 rapports par candidature évaluée). En base vivante, une candidature nouvellement déposée a transitoirement `0` rapport avant d'en avoir `2` ; en SQL, `trg_verif_rapport` borne à $\le 2$ et `trg_verif_candidature` impose exactement `2` rapporteurs distincts avant validation de `admis_audition`.
  2. **`Mandat (24,n) — Siege — (0,n) Personne` :** exprime l'**invariant statutaire** (24 titulaires + $0..n$ suppléants), vérifié en SQL par `fn_verifier_mandat_complet` avant l'ouverture de tout poste ou réunion.
  3. **`Poste (1,3) — TraitePoste — (1,n) Reunion` :** 1 à 3 réunions par poste, avec les 3 réunions chronologiques obligatoires vérifiées avant tout vote (`trg_verif_tour_vote`).
  4. **Absence de lien direct `Poste — CSE` et `Reunion — CSE` :** choix volontaire supprimant tout cycle transitif redondant (`Poste → Mandat → CSE`).

### 2.4 Comparaison critique avec le schéma E/A photographié (NE PAS COPIER SES ERREURS !)

La photo fournie par l'étudiant (issue d'un autre groupe / outil CASE) contient **9 erreurs ou faiblesses de modélisation démontrées** qu'il ne faut surtout pas reproduire :

| # | Erreur dans le schéma de référence (autre groupe) | Pourquoi c'est fautif (cours & énoncé) | Notre solution validée |
|---:|---|---|---|
| 1 | **Aucun identifiant souligné** (`personId`, `publicationId`…) | Viole `Cours67-84.pdf` slides 74–76 (identifiant obligatoirement souligné). | Tous les 16 identifiants sont soulignés. |
| 2 | **`replaces` réflexive `0,1—0,1` sur `Membership` sans rôles** | Viole `Cours67-84.pdf` slides 72–73 : une réflexive **doit** porter des rôles explicites. | Ternaire `Supplee` avec rôles explicites `Titular` / `Substitute` + `Mandat`. |
| 3 | **Absence d'entité `Mandat`** (`startDate`/`endDate` mis dans `SelectionCommitteeCse`) | Impossible de gérer 3 mandats successifs de 4 ans sur 12 ans sans dupliquer la CSE ! | `CSE (1,n) — ADureeMandat — (1,1) Mandat`. |
| 4 | **`VoteRound` (`votesCount`) relié `(1,1)` à `Application`** | **Erreur majeure :** un tour de vote compare *plusieurs* candidats ; mettre `votesCount` dans `VoteRound` relié `(1,1)` à `Application` empêche de regrouper les candidats d'un même tour et ne lie même pas `VoteRound` à `Meeting` ni `Position` ! | `TourVote (1,n) — ObtientVoix(NbVoix) — (0,n) Candidature`, relié à `Poste` et `Reunion`. |
| 5 | **Attributs plats dans `Person`** (`currentRank`, `phdDate`, `hdrDate`, `institution`) | Écrase le grade lors d'une promotion (fausse les requêtes historiques `a`/`b`), interdit le doctorat *en cours* (ATER), ne relie pas les diplômes à la section CNU, texte libre sujet aux fautes de frappe pour l'université. | Entités dédiées `HistoriqueGrade`, `Diplome` (avec `StatutDiplome` + `DateSoutenancePrevue`), `Universite`. |
| 6 | **`isExternal` stocké dans `Membership`** | Attribut redondant (dérivable) sujet à anomalie de mise à jour si la personne change d'université. | Calculé dynamiquement par `p.id_universite IS DISTINCT FROM c.id_universite` (RG-04). |
| 7 | **Absence de `PresentePar` sur `Report`** | Impossible d'enregistrer qu'un suppléant a présenté le rapport d'un titulaire absent (RG-13). | Double association `RedigePar (1,1)` et `PresentePar (0,1)` (slides 81–84). |
| 8 | **Cardinalité `1,n` sur `compose` et `0,n—0,n` sur `practices` (`Teaching`)** | Ne traduit pas le minimum statutaire de 24 titulaires ; rend une ligne de CV `Teaching` (avec `hoursCount`) partagée $n:m$ sans sens métier. | `Mandat (24,n) — Siege` ; `Enseignement (1,1) — AssureEnseignement — (0,n) Personne`. |
| 9 | **Cycle redondant `CSE — host — Meeting — examines — Position — open — CSE` + séparation incohérente `Audition` / `Meeting`** | Crée des chemins redondants contradictoires ; duplique la 2e réunion (`Audition`) hors de `Meeting`. | Hiérarchie acyclique via `Mandat` et 3 types unifiés dans `Reunion`. |

---

## 3. Modélisation relationnelle (`Cours124-142.pdf`, slides 124–142)

### 3.1 La méthode exacte en 3 étapes du Pr Smaïli (à réciter et appliquer sans raccourci à l'écrit !)
1. **Étape 1 (slide 132 & 136) :** Traduire **chaque entité** en relation ET **chaque association** (même `1:n` !) en relation contenant tous les identifiants participants (tous soulignés au départ) + attributs propres. Utiliser des **synonymes** pour les rôles multiples/réflexifs (slide 135 : `NumEnf`, `NumPère`).
2. **Étape 2 (slides 131, 133–134) :** **Examiner les clés** pour vérifier leur **minimalité**. Dès qu'une patte a pour cardinalité maximale `1`, l'identifiant de cette patte détermine l'autre $\implies$ la clé se réduit à cet identifiant.
   - *Exemple cours (slide 134) :* `Représente(<u>NumClient, NumRep</u>)` $\xrightarrow{\text{NumClient} \to \text{NumRep}}$ `Représente(<u>NumClient</u>, NumRep)`.
   - *Exemple projet :* `Depose(<u>IdPersonne, IdCandidature</u>)` $\xrightarrow{\text{IdCandidature} \to \text{IdPersonne}}$ `Depose(<u>IdCandidature</u>, IdPersonne)`.
   - *Exemple ternaire projet :* `Supplee(<u>IdMandat, IdTitulaire, IdSuppleant</u>)` $\xrightarrow{\text{bijection par mandat}}$ `Supplee(<u>IdMandat, IdTitulaire</u>, IdSuppleant)` + 2e clé candidate `(IdMandat, IdSuppleant)`.
3. **Étape 3 (slides 133–134, 137) :** **Fusionner les relations ayant la même clé minimale** (l'identifiant absorbé devient clé étrangère `#`). Conserver les associations dont la clé reste composite (`n:m` / ternaire).
   - *Bilan projet :* $16 + 26 = 42$ relations initiales $\xrightarrow{20\text{ fusions}}$ **$22$ relations métier** (+ 1 table technique `compte_utilisateur` = **23 tables PostgreSQL**).
   - *Audit exhaustif en 9 points des 22 relations et des 8 relations critiques (`Personne`, `Candidature`, `EstAuteur`, `Siege`, `Supplee`, `Mandat`, `TourVote`, `ObtientVoix`) :* voir [03_modele_relationnel.md](../Partie-2-Conception/03_modele_relationnel.md).

### 3.2 Axiomes d'Armstrong et types de DF (slides 139–142) — à savoir par cœur
- **3 axiomes d'Armstrong (slide 139) :**
  1. **Réflexivité :** si $Y \subseteq X$, alors $X \to Y$.
  2. **Augmentation :** si $X \to Y$, alors $X, Z \to Y$ (et $X, Z \to Y, Z$).
  3. **Transitivité :** si $X \to Y$ et $Y \to Z$, alors $X \to Z$.
- **4 règles dérivées (slide 139) :** Pseudo-transitivité ($X \to Y$ et $Y, W \to Z \Rightarrow X, W \to Z$), Additivité ($X \to Y$ et $X \to Z \Rightarrow X \to Y, Z$), Auto-détermination ($X \to X$), Décomposition ($X \to Y, Z \Rightarrow X \to Y$ et $X \to Z$).
- **3 qualifications d'une DF $X \to Y$ (slide 142) :**
  - **Élémentaire :** aucun sous-ensemble strict de $X$ ne détermine $Y$.
  - **Canonique :** $Y$ ne comporte qu'un seul attribut.
  - **Directe :** élémentaire et $Y$ ne dépend pas transitivement de $X$.

### 3.3 Erreurs classiques à éviter à l'écrit et à l'oral
1. **Mettre des clés étrangères (`#Id...`) dans les entités du schéma E/A** $\to$ FAUX ! Les clés étrangères n'existent qu'au niveau relationnel.
2. **Sauter la relation intermédiaire au passage E/A $\to$ relationnel** $\to$ À l'écrit, toujours écrire l'association initiale, justifier la simplification de clé par la DF, puis la fusion !
3. **Confondre 1FN\*, 2FN\* et BCNF sur `Mandat` et `TourVote`** $\to$ `Mandat` et `TourVote` ont une **DF partielle sur une clé candidate composite** (`DateDebutMandat → DateFinMandat` sur `(IdCSE, DateDebutMandat)` ; `IdPoste → IdReunion` sur `(IdPoste, RangVise, NumeroTour)`), donc ils sont strictement en **1FN\*** (et non en 2FN ou 3FN), tandis que `Qualification` et `Reunion` (clé mono-attribut) ont une DF transitive (**2FN\***), et les **18 autres** sont en **BCNF**.
4. **Dire que « BCNF = tout déterminant est une clé candidate »** $\to$ FAUX ! Définition exacte : tout déterminant d'une DF non triviale est une **superclé** (contient au moins une clé candidate, sans être forcément minimale).
5. **Confondre la fusion B-arbre avec $2n-1$ clés** $\to$ Non ! Lors d'un sous-remplissage à $n-1$ clés, la fusion réunit la page ($n-1$), une sœur à $n$ clés et $1$ séparateur du père $= (n-1) + n + 1 = \mathbf{2n}$ clés !

---

## 4. Exercices écrits corrigés (Application directe au projet + Annale 2012)

*(Voir aussi le corrigé intégral de `ExamBDD2012.pdf` dans [11_Exercices_Corriges.md](Revision/11_Exercices_Corriges.md).)*

### Exercice E1 — Passage E/A $\to$ Relationnel selon la méthode exacte du Pr Smaïli (extrait CSE)
**Énoncé :** Appliquer les 3 étapes de `Cours124-142.pdf` (slides 132–135) sur le sous-schéma : `Personne(IdPers, Nom)`, `Rapport(IdRap, Conclusion)`, `RedigePar (1,1)—(0,n)`, `PresentePar (0,1)—(0,n)`, `Mandat(IdMandat)`, `Supplee` ternaire (`Titulaire`, `Suppleant`, `Mandat`).

**Corrigé :**
1. **Étape 1 (transformation brute + synonymes slide 135) :**
   - `Personne(<u>IdPers</u>, Nom)`, `Rapport(<u>IdRap</u>, Conclusion)`, `Mandat(<u>IdMandat</u>)`
   - `RedigePar(<u>IdRap, IdRapporteur</u>)`, `PresentePar(<u>IdRap, IdPresentateur</u>)`
   - `Supplee(<u>IdMandat, IdTitulaire, IdSuppleant</u>)`
2. **Étape 2 (simplification des clés minimales, slide 133) :**
   - `IdRap → IdRapporteur` (cardinalité `1,1`) $\implies$ `RedigePar(<u>IdRap</u>, IdRapporteur)`
   - `IdRap → IdPresentateur` (cardinalité `0,1`) $\implies$ `PresentePar(<u>IdRap</u>, IdPresentateur)`
   - Dans `Supplee`, `(IdMandat, IdTitulaire) → IdSuppleant` et `(IdMandat, IdSuppleant) → IdTitulaire` $\implies$ clé minimale `<u>(IdMandat, IdTitulaire)</u>` + 2e clé candidate `(IdMandat, IdSuppleant)`.
3. **Étape 3 (fusion sur même clé minimale) :**
   - Fusion de `Rapport`, `RedigePar` et `PresentePar` sur `IdRap` $\implies$ `Rapport(<u>IdRap</u>, Conclusion, #IdRapporteur, #IdPresentateur)` (`#IdPresentateur` nullable car `0,1`).
   - `Supplee(<u>#IdMandat, #IdTitulaire</u>, #IdSuppleant)` est conservée (clé composite) avec `UNIQUE(IdMandat, IdSuppleant)`.

### Exercice E2 — Démonstration par axiomes d'Armstrong (type `Cours124-142.pdf`, slides 140–141)
**Énoncé :** Dans une relation `AffectationPoste(IdCand, IdPoste, IdMandat, IdCSE, IdUniv, Ville)`, on donne : (1) `IdCand → IdPoste`, (2) `IdPoste → IdMandat`, (3) `IdMandat → IdCSE`, (4) `IdCSE → IdUniv, Ville`. Montrer que `IdCand → Ville` et indiquer la forme normale.

**Corrigé :**
1. `IdCand → IdPoste` (donnée 1) et `IdPoste → IdMandat` (donnée 2) $\implies$ `IdCand → IdMandat` (transitivité).
2. `IdCand → IdMandat` et `IdMandat → IdCSE` (donnée 3) $\implies$ `IdCand → IdCSE` (transitivité).
3. `IdCand → IdCSE` et `IdCSE → IdUniv, Ville` (donnée 4) $\implies$ `IdCand → IdUniv, Ville` (transitivité).
4. `IdCand → Ville` (décomposition). $\blacksquare$
- **Forme normale :** 2FN (clé simple `IdCand`), **viole la 3FN et la BCNF** à cause de la chaîne transitive d'attributs non clés `IdPoste → IdMandat → IdCSE → IdUniv, Ville` ! C'est exactement pourquoi notre schéma CSE décompose ces 5 entités sans jamais stocker `#IdCSE` dans `Poste`.

### Exercice E3 — Trace complète B-arbre (`Cours1-39.pdf`, slides 16–24)
**Énoncé :** Dans un B-arbre d'ordre $n = 2$ (max 4 clés, min 2 clés hors racine), insérer dans l'ordre `10, 20, 30, 40, 50, 60, 70, 80, 90`. Quel est le taux d'occupation des feuilles ? Pourquoi est-ce proche de notre Stratégie C (`52.5%`) ?

**Corrigé :**
1. `10, 20, 30, 40` $\to$ racine `[10, 20, 30, 40]`.
2. `+ 50` $\to$ débordement (5 clés), médiane `30` monte $\to$ racine `[30]`, feuilles `[10, 20] | [40, 50]`.
3. `+ 60, 70` $\to$ feuille droite `[40, 50, 60, 70]`.
4. `+ 80` $\to$ débordement, médiane `60` monte $\to$ racine `[30, 60]`, feuilles `[10, 20] | [40, 50] | [70, 80]`.
5. `+ 90` $\to$ feuille droite `[70, 80, 90]`.
- Les feuilles de gauche restent figées à exactement $n = 2$ clés (50 % de remplissage !). C'est exactement le phénomène observé sur notre Stratégie C (`(player_id, game_id)`) où la croissance monotone de `game_id` fait converger le taux d'occupation vers **52,5 %** (contre **67,6 %** en arrivée pseudo-aléatoire sur les Stratégies A et B).
