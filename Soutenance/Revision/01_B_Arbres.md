# Fiche 01 — Les B-arbres : principes, structure et propriétés

> **Sources disponibles utilisées :** `Documentation/Cours/Cours1-39.pdf` (Pr K. Smaïli, diapositives 13 à 18 et 39) ; mise en pratique dans `Partie-1-B-Arbre/btree.py`.

---

## 1. Contexte : organisation physique et index hiérarchisé

D'après `Cours1-39.pdf` (slides 10–16) :
- **Organisation séquentielle indexée** : un fichier d'index associe des clés à des adresses d'enregistrements, ce qui évite le balayage séquentiel $O(N)$.
- **Index hiérarchisé** : lorsque le fichier contient un très grand nombre d'enregistrements, l'index lui-même devient volumineux ; on construit alors un **index d'index** arborescent.
- **Définition du B-arbre** (Bayer et McCreight, 1972 ; slide 16) : arbre de recherche multi-voies ayant la propriété essentielle de **ne jamais devenir dégénéré** (contrairement à un arbre binaire de recherche simple sur données triées).
- **B-arbre et B$^+$-arbre dans les SGBD** (slide 15) : le B-arbre (ou sa variante B$^+$-arbre) est l'index par défaut de PostgreSQL, MySQL/InnoDB, SQLite, Oracle et SQL Server.

---

## 2. Propriétés d'un B-arbre d'ordre $n$ (convention du cours)

Dans la convention du cours (`Cours1-39.pdf`, slides 16–18 et 31), un B-arbre est paramétré par son **ordre $n \ge 1$** (exemple principal du cours : $n = 2$) :

1. **Capacité maximale d'une page (nœud)** :
   - au plus **$2n$ clés** (soit $4$ clés pour $n = 2$),
   - au plus **$2n + 1$ sous-arbres / enfants** (soit $5$ enfants pour $n = 2$).
2. **Remplissage minimal** :
   - toute page **autre que la racine** contient au moins **$n$ clés** (soit $2$ clés pour $n = 2$),
   - la racine (si l'arbre n'est pas vide) contient au moins **$1$ clé**.
3. **Ordre intra-page** : à chaque instant, les clés d'une page sont maintenues en ordre strictement croissant ($k_0 < k_1 < \dots < k_{x-1}$).
4. **Séparation stricte** : si une page interne contient $x$ clés, elle possède exactement **$x + 1$ sous-arbres** $p_0, \dots, p_x$ tels que :
   - le sous-arbre gauche $p_i$ ne contient que des clés strictement inférieures à $k_i$,
   - le sous-arbre droit $p_{i+1}$ ne contient que des clés strictement supérieures à $k_i$.
5. **Équilibrage parfait** : toutes les **feuilles** se trouvent exactement au **même niveau** (même profondeur).

---

## 3. Structure d'une page et représentation en C++ (slide 39)

Le cours donne explicitement la structure C++ suivante (`Cours1-39.pdf`, slide 39) :

```cpp
constexpr int NB_CLES_MAX = /* 2 * n selon l'ordre n du B-arbre */;

struct Page;

struct Cellule {
    std::string cle;
    Page* pt;           // sous-arbre des clés > cle
};

struct Page {
    int nb_cellules_utilisees; // entre 0 et NB_CLES_MAX (au moins n hors racine)
    Page* pt0;                 // sous-arbre des clés < tab_cellules[0].cle
    std::array<Cellule, NB_CLES_MAX> tab_cellules;
};
```

**Correspondance exacte avec notre implémentation Python (`btree.py`) :**
- `pt0` $\leftrightarrow$ `page.enfants[0]`
- `tab_cellules[i].cle` $\leftrightarrow$ `page.cles[i]`
- `tab_cellules[i].pt` $\leftrightarrow$ `page.enfants[i + 1]`
- Ajout projet pour les clés répétées : `page.valeurs[i]` stocke la liste des enregistrements liés à `page.cles[i]`.

---

## 4. Encadrement de la hauteur $h$ (formule clé pour l'examen)

Soit $K$ le nombre de clés distinctes stockées dans un B-arbre d'ordre $n$, et $h$ sa hauteur (nombre de niveaux de pages, avec $h = 1$ pour un arbre réduit à une racine non vide) :

- **Hauteur minimale** (toutes les pages pleines à $2n$ clés, facteur de branchement $2n + 1$) :
  $$h_{\min} = \left\lceil \log_{2n+1}(K + 1) \right\rceil$$
- **Hauteur maximale** (racine à $1$ clé, autres pages à $n$ clés, facteur de branchement $n + 1$) :
  $$h_{\max} = 1 + \left\lfloor \log_{n+1}\!\left(\frac{K + 1}{2}\right) \right\rfloor$$

**Application numérique (projet NBA, 136 189 box scores, $n = 2$) :**
- **Stratégie A (`player_id`, $K = 990$) :** $h_{\min} = \lceil \log_5(991) \rceil = 5$, $h_{\max} = 1 + \lfloor \log_3(495{,}5) \rfloor = 6$ ; mesuré : **$h = 5$** ($366$ pages, remplissage $67{,}62\,\%$).
- **Stratégie B (`(player_id, season)`, $K = 2\,823$) :** $h_{\min} = 5$, $h_{\max} = 7$ ; mesuré : **$h = 6$** ($1\,044$ pages, remplissage $67{,}60\,\%$).
- **Stratégie C (`(player_id, game_id)`, $K = 136\,189$) :** $h_{\min} = \lceil \log_5(136\,190) \rceil = 8$, $h_{\max} = 1 + \lfloor \log_3(68\,095) \rfloor = 11$ ; mesuré : **$h = 10$** ($64\,828$ pages, remplissage $52{,}52\,\%$).

---

## 5. Points pièges fréquents à l'examen écrit

1. **Ne pas confondre l'ordre $n$ (convention du cours : $\min = n$, $\max = 2n$ clés)** avec la convention de Knuth ($m$ = nombre maximal de pointeurs). Toujours rappeler explicitement la convention utilisée sur la copie !
2. **Ne jamais laisser une feuille à un niveau différent des autres** : si un dessin a des feuilles à des profondeurs inégales, l'arbre n'est **pas** un B-arbre.
3. **Compter les pointeurs d'une page interne** : $x$ clés $\implies$ toujours $x + 1$ enfants (ni $x$, ni $x + 2$).
4. **Distinction B-arbre vs B$^+$-arbre** : dans un B-arbre classique, les clés/données se trouvent aussi dans les nœuds internes ; dans un B$^+$-arbre, toutes les données (ou pointeurs de données) sont regroupées dans les feuilles chaînées entre elles.
