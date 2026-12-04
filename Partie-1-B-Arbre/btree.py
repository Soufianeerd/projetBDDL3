"""Implémentation personnelle d'un B-arbre selon la convention du cours
(Pr K. Smaïli, Université de Lorraine — Cours1-39.pdf, slides 16 à 24 et 39).

Convention du cours (ordre n, par défaut n = 2) :
- Une page contient au maximum 2*n clés et 2*n + 1 enfants.
- Une page hors racine contient au minimum n clés.
- Les clés d'une page sont toujours maintenues dans l'ordre croissant.
- Pour une page interne à x clés, il y a x + 1 enfants :
    enfants[i] contient les clés strictement inférieures à cles[i],
    enfants[i + 1] contient les clés strictement supérieures à cles[i].
- Toutes les feuilles sont au même niveau.
- Division après débordement : lorsqu'une page atteint 2*n + 1 clés,
  la clé médiane (indice n) remonte dans la page mère ; les n clés
  inférieures restent à gauche, les n clés supérieures vont dans une
  nouvelle page à droite.

Hypothèse technique D-03 (clés dupliquées) :
- Chaque clé est associée à une liste d'enregistrements dans `valeurs`.
- Si une clé déjà présente est insérée, l'enregistrement est ajouté
  à sa liste sans dupliquer la clé dans l'arbre.
"""

from __future__ import annotations
from typing import Any


class Page:
    """Représente une page (nœud ou feuille) d'un B-arbre.

    Parallèle avec la slide 39 du cours (structure C++) :
    - `enfants[0]` joue le rôle de `pt0` ;
    - pour chaque indice i, `(cles[i], enfants[i + 1])` joue le rôle
      de `tab_cellules[i] = {cle, pt}`.
    """

    def __init__(self, est_feuille: bool = True) -> None:
        self.est_feuille: bool = est_feuille
        self.cles: list[Any] = []
        self.valeurs: list[list[Any]] = []
        self.enfants: list[Page] = []

    def __repr__(self) -> str:
        return f"Page(cles={self.cles}, feuille={self.est_feuille})"


class BArbre:
    """B-arbre d'ordre n (max 2*n clés par page, min n clés hors racine)."""

    def __init__(self, ordre: int = 2) -> None:
        if ordre < 1:
            raise ValueError("L'ordre n du B-arbre doit être >= 1.")
        self.ordre: int = ordre          # n
        self.max_cles: int = 2 * ordre   # 2n
        self.racine: Page = Page(est_feuille=True)

    # ------------------------------------------------------------------
    # ÉTAPE 1 — Noyau du B-arbre (recherche, insertion, division)
    # ------------------------------------------------------------------

    def rechercher(self, cle: Any) -> list[Any] | None:
        page = self.racine

        while True:
            i = 0

            while i < len(page.cles) and cle > page.cles[i]:
                i += 1

            if i < len(page.cles) and page.cles[i] == cle:
                return page.valeurs[i]

            if page.est_feuille:
                return None

            page = page.enfants[i]

    def inserer(self, cle: Any, enregistrement: Any = None) -> None:
        """Insère le couple (cle, enregistrement) dans le B-arbre.

        Stratégie du cours (slides 19-24) :
        1. Descente récursive jusqu'à la feuille cible ;
        2. Si débordement (> 2*n clés), division de la page et remontée
           de la clé médiane (avec sa liste de valeurs et la nouvelle page droite) ;
        3. Si la racine elle-même déborde, création d'une nouvelle racine
           contenant uniquement la clé médiane et ayant 2 enfants.
        """
        promotion = self._inserer_recursif(self.racine, cle, enregistrement)
        if promotion is not None:
            cle_med, val_med, droite = promotion
            nouvelle_racine = Page(est_feuille=False)
            nouvelle_racine.cles = [cle_med]
            nouvelle_racine.valeurs = [val_med]
            nouvelle_racine.enfants = [self.racine, droite]
            self.racine = nouvelle_racine

    def _inserer_recursif(
        self, page: Page, cle: Any, enregistrement: Any
    ) -> tuple[Any, list[Any], Page] | None:
        """Insère (cle, enregistrement) dans le sous-arbre enraciné en `page`.

        Retourne :
        - None si aucun débordement ne remonte au parent ;
        - (cle_mediane, valeurs_mediane, nouvelle_page_droite) si `page`
          a débordé (len(page.cles) > self.max_cles) et a été divisée.
        """
        i = 0
        while i < len(page.cles) and cle > page.cles[i]:
            i += 1

        if i < len(page.cles) and page.cles[i] == cle:
            page.valeurs[i].append(enregistrement)
            return None

        if page.est_feuille:
            page.cles.insert(i, cle)
            page.valeurs.insert(i, [enregistrement])
        else:
            promotion = self._inserer_recursif(page.enfants[i], cle, enregistrement)
            if promotion is not None:
                cle_med, val_med, droite = promotion
                page.cles.insert(i, cle_med)
                page.valeurs.insert(i, val_med)
                page.enfants.insert(i + 1, droite)

        if len(page.cles) > self.max_cles:
            return self._diviser_page(page)
        return None

    def _diviser_page(self, page: Page) -> tuple[Any, list[Any], Page]:
        """Divise une page en débordement (contenant exactement 2*n + 1 clés).

        - La clé médiane est à l'indice `milieu = self.ordre` (soit n).
        - `page` conserve les n clés de gauche (indices 0 .. n-1).
        - Une nouvelle `Page` (même `est_feuille`) reçoit les n clés de droite
          (indices n+1 .. 2n).
        - Si `page` n'est pas une feuille, ses 2n + 2 enfants sont répartis :
          indices 0 .. n restent dans `page`,
          indices n+1 .. 2n+1 vont dans la nouvelle page droite.
        - Retourne `(cle_mediane, valeurs_mediane, droite)`.
        """
        milieu = self.ordre
        cle_mediane = page.cles[milieu]
        valeurs_mediane = page.valeurs[milieu]

        droite = Page(est_feuille=page.est_feuille)
        droite.cles = page.cles[milieu + 1:]
        droite.valeurs = page.valeurs[milieu + 1:]

        page.cles = page.cles[:milieu]
        page.valeurs = page.valeurs[:milieu]

        if not page.est_feuille:
            droite.enfants = page.enfants[milieu + 1:]
            page.enfants = page.enfants[:milieu + 1]

        return cle_mediane, valeurs_mediane, droite

    # ------------------------------------------------------------------
    # ÉTAPE 2 — Méthodes d'observation et de vérification
    # ------------------------------------------------------------------

    def parcours_ordonne(self) -> list[tuple[Any, list[Any]]]:
        """Retourne la liste ordonnée des couples (cle, liste_enregistrements)."""
        resultat: list[tuple[Any, list[Any]]] = []

        def _infixe(page: Page) -> None:
            if page.est_feuille:
                for i in range(len(page.cles)):
                    resultat.append((page.cles[i], page.valeurs[i]))
            else:
                for i in range(len(page.cles)):
                    _infixe(page.enfants[i])
                    resultat.append((page.cles[i], page.valeurs[i]))
                _infixe(page.enfants[-1])

        _infixe(self.racine)
        return resultat

    def hauteur(self) -> int:
        """Retourne la hauteur de l'arbre (0 si vide, 1 si racine feuille non vide, ...)."""
        if len(self.racine.cles) == 0:
            return 0
        h = 1
        page = self.racine
        while not page.est_feuille:
            page = page.enfants[0]
            h += 1
        return h

    def compter_pages(self) -> int:
        """Retourne le nombre total de pages dans le B-arbre."""
        def _compter(page: Page) -> int:
            return 1 + sum(_compter(enfant) for enfant in page.enfants)

        return _compter(self.racine)

    def afficher(self) -> str:
        """Retourne une représentation textuelle niveau par niveau de l'arbre."""
        lignes: list[str] = []
        niveau: list[Page] = [self.racine]
        profondeur = 0
        while niveau:
            contenu = " | ".join(str(p.cles) for p in niveau)
            lignes.append(f"Niveau {profondeur} : {contenu}")
            niveau = [enfant for p in niveau for enfant in p.enfants]
            profondeur += 1
        return "\n".join(lignes)

    def verifier_proprietes(self) -> tuple[bool, list[str]]:
        """Vérifie tous les invariants d'un B-arbre (convention du cours)."""
        erreurs: list[str] = []
        profondeurs_feuilles: set[int] = set()

        def _verifier(
            page: Page,
            est_racine: bool,
            profondeur: int,
            borne_min: Any,
            borne_max: Any,
        ) -> None:
            nb_cles = len(page.cles)

            if nb_cles != len(page.valeurs):
                erreurs.append(
                    f"Profondeur {profondeur} : len(cles)={nb_cles} != len(valeurs)={len(page.valeurs)}."
                )

            if nb_cles > self.max_cles:
                erreurs.append(
                    f"Profondeur {profondeur} : débordement ({nb_cles} > {self.max_cles} clés)."
                )

            if not est_racine and nb_cles < self.ordre:
                erreurs.append(
                    f"Profondeur {profondeur} : sous-remplissage ({nb_cles} < {self.ordre} clés)."
                )

            if est_racine and not page.est_feuille and nb_cles < 1:
                erreurs.append("Racine interne vide.")

            for i in range(nb_cles):
                cle = page.cles[i]
                if i + 1 < nb_cles and not (cle < page.cles[i + 1]):
                    erreurs.append(
                        f"Profondeur {profondeur} : clés non strictement ordonnées ({cle} >= {page.cles[i + 1]})."
                    )
                if borne_min is not None and not (cle > borne_min):
                    erreurs.append(
                        f"Profondeur {profondeur} : clé {cle} <= borne_min {borne_min}."
                    )
                if borne_max is not None and not (cle < borne_max):
                    erreurs.append(
                        f"Profondeur {profondeur} : clé {cle} >= borne_max {borne_max}."
                    )
                if i < len(page.valeurs) and len(page.valeurs[i]) == 0:
                    erreurs.append(
                        f"Profondeur {profondeur} : liste d'enregistrements vide pour clé {cle}."
                    )

            if page.est_feuille:
                if len(page.enfants) != 0:
                    erreurs.append(
                        f"Profondeur {profondeur} : feuille avec {len(page.enfants)} enfant(s)."
                    )
                profondeurs_feuilles.add(profondeur)
            else:
                if len(page.enfants) != nb_cles + 1:
                    erreurs.append(
                        f"Profondeur {profondeur} : {nb_cles} clés mais {len(page.enfants)} enfants (attendu {nb_cles + 1})."
                    )
                for i, enfant in enumerate(page.enfants):
                    sous_min = borne_min if i == 0 else page.cles[i - 1]
                    sous_max = borne_max if i == nb_cles else page.cles[i]
                    _verifier(enfant, False, profondeur + 1, sous_min, sous_max)

        _verifier(self.racine, True, 0, None, None)

        if len(profondeurs_feuilles) != 1:
            erreurs.append(
                f"Feuilles à des profondeurs différentes : {sorted(profondeurs_feuilles)}."
            )

        return len(erreurs) == 0, erreurs
