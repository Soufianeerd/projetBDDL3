# Partie II — Analyse des besoins et règles de gestion (CSE)

**Sources** : Énoncé du projet (p. 1–4, Pr K. Smaïli & A. Laggoun), `Cours67-84.pdf` (slides 67–84), `Cours124-142.pdf` (slides 124–142).

## 1. Les 20 règles de gestion

### A. Personnes, statuts et cumul de rôles
- **RG-01 (Identité unique)** : Une personne physique (candidat, membre de CSE, auteur) est représentée une seule fois sans duplication d'identité.
- **RG-02 (Cumul membre / candidat)** : Un `MC` ou `CR` peut être simultanément membre d'une CSE et candidat sur un poste de `PR` (§2.1).
- **RG-03 (Multi-appartenance CSE)** : Une même personne peut siéger dans plusieurs CSE (§3.3, requête `e`).
- **RG-04 (Membres extérieurs)** : Le rattachement d'une personne à son université/organisme d'origine permet d'identifier automatiquement les membres extérieurs à l'université de la CSE (§3.1).

### B. Disciplines, qualifications CNU et diplômes
- **RG-05 (Section CNU)** : Chaque discipline est identifiée par son numéro de section CNU (§2.2).
- **RG-06 (Qualification CNU)** : Valable **4 ans** dans une section CNU ; permet de candidater devant toute CSE de cette discipline partout en France (§2.2).
- **RG-07 (Conditions de diplôme)** (§2.1) : `ATER` = doctorat en cours (`StatutDiplome = 'EnCours'`) ; `MC` = doctorat obtenu dans la discipline ; `PR` = HDR obtenue dans la discipline.
- **RG-08 (Dossier / CV)** : Référence les publications internationales (revues et congrès), les enseignements effectués et les charges administratives (§2.3, requête `c`).

### C. Commissions de spécialistes (CSE), mandats, bureau et suppléance
- **RG-09 (Définition et mandat)** : Une CSE relève d'une université et d'une section CNU ; elle est élue pour **4 ans** (§3.1).
- **RG-10 (Effectif et parité)** : **24 membres titulaires** : 12 `PR`/`DR` (collège `PR_DR`) et 12 `MC`/`CR` (collège `MC_CR`). La commission ne peut pas être composée uniquement de `DR` et `CR` et comporte des membres extérieurs (§3.1).
- **RG-11 (Formation restreinte PR)** : Pour les postes de `PR`, seuls les 12 `PR`/`DR` de la CSE recrutent (rapports, auditions, votes plafonnés à 12 voix) (§3.1).
- **RG-12 (Bureau)** : Composé de 3 titulaires : un **Président** (`PR`), un **Vice-président** (`PR`) et un **Assesseur** (`MC`) (§3.2).
- **RG-13 (Titulaires et suppléants)** : Le suppléant doit être du **même collège** que le titulaire (`PR`/`DR` ou `MC`/`CR`). Il assiste dans tous les cas aux réunions et présente les rapports du titulaire en cas d'absence de celui-ci (§3.3).

### D. Déroulement du recrutement en trois réunions
- **RG-14 (Postes et réunions)** : Une CSE traite plusieurs postes en **3 réunions** : `Preselection`, `Audition`, `SelectionClassement` (§4).
- **RG-15 (Présences et absences)** : Enregistrement des présences/absences et de la qualité en audition (`MembreAudition`, `AuditeurLibre`) (§3.3, §4.2).
- **RG-16 (Présélection et rapports)** : Exactement **2 rapporteurs** par candidature (uniquement `PR`/`DR` pour un poste `PR`) ; conclusion et caractère positif/négatif enregistrés ; un double avis négatif exclut définitivement le candidat de l'audition (§4.1).
- **RG-17 (Audition)** : Exposé de 20 minutes suivi de questions ; résultat d'audition enregistré (§4.2).
- **RG-18 (Votes et classement)** : Conservation des voix de chaque candidat à chaque tour de vote ; sélection d'au plus **5 candidats classés** par poste (affectation en cascade en cas de refus) (§4.3).

### E. Conservation, confidentialité et statistiques
- **RG-19 (Conservation 12 ans)** : Tous les résultats intermédiaires et finaux sont conservés pendant **12 ans** (§5).
- **RG-20 (Règles d'accès et statistiques)** : Classements finaux publics ; détail des votes réservé au président de la CSE ; un candidat ne consulte que ses propres rapports ; un membre de CSE consulte tous les rapports de sa commission ; statistiques globales sur les recrutements (§5).

## 2. Hypothèses explicites
1. **Qualification CNU pour ATER** : Exigée par déclencheur pour `MC` et `PR`, non bloquante pour `ATER` (doctorat en cours requis).
2. **Sens des requêtes `a` et `b`** : Personnes de corps actuel `MC` déposant une candidature à Nancy (resp. Nancy et Paris), conformément au §2.1.
3. **Cinq dernières années (requête `g`)** : Calcul dynamique `EXTRACT(YEAR FROM CURRENT_DATE)::INT - 4` à `EXTRACT(YEAR FROM CURRENT_DATE)::INT` (2022–2026 en décembre 2026).
