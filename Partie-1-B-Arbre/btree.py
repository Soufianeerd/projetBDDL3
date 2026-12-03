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
    # ÉTAPE 1 — À implémenter par l'étudiant (noyau du B-arbre)
    # ------------------------------------------------------------------

    def rechercher(self, cle: Any) -> list[Any] | None:
        """Recherche une clé dans le B-arbre.

        Retourne la liste des enregistrements associés à `cle` si trouvée,
        ou None si la clé n'existe pas dans l'arbre.
        """
        # TODO (Étape 1.1) : descendre depuis `self.racine` jusqu'à trouver `cle`
        # ou atteindre une feuille.
        raise NotImplementedError("À implémenter : rechercher")

    def inserer(self, cle: Any, enregistrement: Any = None) -> None:
        """Insère le couple (cle, enregistrement) dans le B-arbre.

        Stratégie du cours (slides 19-24) :
        1. Descente récursive jusqu'à la feuille cible ;
        2. Si débordement (> 2*n clés), division de la page et remontée
           de la clé médiane (avec sa liste de valeurs et la nouvelle page droite) ;
        3. Si la racine elle-même déborde, création d'une nouvelle racine
           contenant uniquement la clé médiane et ayant 2 enfants.
        """
        # TODO (Étape 1.2) : appeler `_inserer_recursif(self.racine, cle, enregistrement)`.
        # Si un débordement remonte jusqu'ici, créer une nouvelle racine.
        raise NotImplementedError("À implémenter : inserer")

    def _inserer_recursif(
        self, page: Page, cle: Any, enregistrement: Any
    ) -> tuple[Any, list[Any], Page] | None:
        """Insère (cle, enregistrement) dans le sous-arbre enraciné en `page`.

        Retourne :
        - None si aucun débordement ne remonte au parent ;
        - (cle_mediane, valeurs_mediane, nouvelle_page_droite) si `page`
          a débordé (len(page.cles) > self.max_cles) et a été divisée.
        """
        # TODO (Étape 1.3) :
        # 1. Trouver l'indice `i` de la première clé >= `cle` dans `page.cles`.
        # 2. Si `i < len(page.cles)` et `page.cles[i] == cle` :
        #       clé déjà présente -> ajouter `enregistrement` à `page.valeurs[i]` et retourner None.
        # 3. Si `page.est_feuille` :
        #       insérer `cle` à l'indice `i` dans `page.cles`
        #       et `[enregistrement]` à l'indice `i` dans `page.valeurs`.
        #    Sinon :
        #       appeler récursivement sur `page.enfants[i]`.
        #       Si une promotion `(cle_med, val_med, page_droite)` remonte :
        #           insérer `cle_med` à l'indice `i` de `page.cles`,
        #           `val_med` à l'indice `i` de `page.valeurs`,
        #           `page_droite` à l'indice `i + 1` de `page.enfants`.
        # 4. Si `len(page.cles) > self.max_cles` :
        #       retourner `self._diviser_page(page)`.
        # 5. Sinon retourner None.
        raise NotImplementedError("À implémenter : _inserer_recursif")

    def _diviser_page(self, page: Page) -> tuple[Any, list[Any], Page]:
        """Divise une page en débordement (contenant exactement 2*n + 1 clés).

        - La clé médiane est à l'indice `milieu = self.ordre` (soit n).
        - `page` conserve les n clés de gauche (indices 0 .. n-1).
        - Une nouvelle `Page` (même `est_feuille`) reçoit les n clés de droite
          (indices n+1 .. 2n).
        - Si `page` n'est pas une feuille, ses 2n + 2 enfants sont répartis :
          indices 0 .. n restent dans `page`,
          indices n+1 .. 2n+1 vont dans la nouvelle page droite.
        - Retourne `(cle_mediane, valeurs_mediane, page_droite)`.
        """
        # TODO (Étape 1.4) : implémenter la division exacte décrite ci-dessus.
        raise NotImplementedError("À implémenter : _diviser_page")

    # ------------------------------------------------------------------
    # ÉTAPE 2 — Méthodes d'observation et de vérification (à implémenter)
    # ------------------------------------------------------------------

    def parcours_ordonne(self) -> list[tuple[Any, list[Any]]]:
        """Retourne la liste ordonnée des couples (cle, liste_enregistrements)."""
        raise NotImplementedError("Étape 2 : parcours_ordonne")

    def hauteur(self) -> int:
        """Retourne la hauteur de l'arbre (0 si vide, 1 si racine feuille non vide, ...)."""
        raise NotImplementedError("Étape 2 : hauteur")

    def compter_pages(self) -> int:
        """Retourne le nombre total de pages dans le B-arbre."""
        raise NotImplementedError("Étape 2 : compter_pages")

    def afficher(self) -> str:
        """Retourne une représentation textuelle niveau par niveau de l'arbre."""
        raise NotImplementedError("Étape 2 : afficher")

    def verifier_proprietes(self) -> tuple[bool, list[str]]:
        """Vérifie tous les invariants d'un B-arbre (convention du cours)."""
        raise NotImplementedError("Étape 2 : verifier_proprietes")
