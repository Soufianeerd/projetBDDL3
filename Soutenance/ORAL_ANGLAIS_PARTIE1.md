# Entraînement Oral en Anglais — Partie I (B-Tree Defense Script & Q&A)

> **Objectif** : Phrases courtes, vocabulaire technique simple et précis, faciles à prononcer et à défendre devant Pr K. Smaïli et A. Laggoun.

---

## 1. Script oral slide par slide (~4–5 minutes pour la Partie I)

### Slide 1–2 — Introduction (30 s)
> "Good morning. My name is Soufiane El Rhadi, L3 MIAGE student. I completed this database project individually. As required by the specification, I will present the first part—our B-tree implementation in Python—in English, and then move to the CSE relational database design."

### Slide 3 — Dataset Description (45 s)
> "For Part I, we needed at least 10,000 real records. I collected the official French postal-code dataset published by La Poste on `data.gouv.fr` under the Open Licence 2.0. It contains exactly **39,192 records** with zero malformed rows. I indexed the records by their INSEE municipality code, which gives **35,007 distinct keys**. An interesting real-world feature is that **2,298 municipalities** have several postal codes—for example, Nancy (`54395`) has two records and Metz (`57463`) has three. This directly guided how we handle duplicate keys."

### Slide 4 — Course Convention & Invariants (45 s)
> "My implementation strictly follows the Bayer and McCreight convention taught in class, with order **n equals 2**. Each page stores at most **2n = 4 keys** and **5 children**. Every page except the root stores at least **n = 2 keys**, keys inside a page stay sorted, and all leaves lie at the exact same depth. When a page overflows to 5 keys, we perform a **bottom-up split**: the median key at index 2 moves up to the parent. For 35,007 distinct keys with n = 2, theory guarantees a tree height between **7 and 9**, ensuring logarithmic lookup time."

### Slide 5 — Data Structures & Duplicate Keys (45 s)
> "In Python, each `Page` holds `est_feuille`, `cles`, `valeurs`, and `enfants`. This matches the C++ structure from slide 39: `enfants[0]` corresponds to `pt0`, and each pair `(cles[i], enfants[i+1])` corresponds to `tab_cellules[i]`. Because the course slides only show unique keys without record payloads, I made two explicit decisions: first, each key maps to its full CSV dictionary; second, `valeurs[i]` is a **list of records**, so inserting a duplicate key appends the record without breaking the strict separation `left < key < right`."

### Slide 6 — Core Algorithms Walkthrough (60 s)
> "Let me explain the four core methods:
> - `rechercher` descends iteratively from the root, scans `page.cles` until finding the key, reaching a leaf, or following `page.enfants[i]`.
> - `_diviser_page` runs when a page overflows to 5 keys: the median at index `milieu = n = 2` is promoted; keys `[:2]` stay on the left and `[3:]` move to a new right page. If the page is internal, its 6 children split at `milieu + 1 = 3` so that each 2-key page gets 3 children.
> - `_inserer_recursif` appends on a duplicate key, inserts into a leaf or recurses into `enfants[i]`, and inserts any promoted median at index `i` with its right child at `i + 1`.
> - Finally, `inserer` creates a new root only when a split reaches the top—which is why all leaves always stay at the same depth."

### Slide 7 — Tests, Benchmarks & Live Demo (45 s)
> "We test the implementation on two suites: first, unit tests reproducing the exact course walkthrough from slides 18 to 24 (inserting `O`, `S`, and `W`); second, full ingestion of all 39,192 records with an automated invariant checker and performance benchmarks across orders `n = 2, 4, 8, 16, 32` compared to a linear scan. I can now demonstrate the live execution."

---

## 2. Simulation des questions pièges du professeur (Q&A en anglais)

1. **Q: Point to the exact line in `_diviser_page` where children are split. Why `milieu + 1` instead of `milieu`?**
   - *A:* "Because the median key at index `milieu` moves up to the parent, leaving `milieu` ($n$) keys in the left page. In a B-tree, a page with $n$ keys must have $n + 1$ children, so `page.enfants[:milieu + 1]` keeps indices `0` to `n`, and `page.enfants[milieu + 1:]` gives indices `n+1` to `2n+1` to the right page."
2. **Q: Why does `_inserer_recursif` insert `page_droite` at `i + 1` and not at `i`?**
   - *A:* "We descended into `page.enfants[i]`, which became the left half containing keys smaller than `cle_med`. The newly created `page_droite` contains keys strictly greater than `cle_med`, so it must be placed immediately to the right of `cle_med`, which is index `i + 1`."
3. **Q: What happens if you insert keys already sorted in ascending order (`1, 2, 3, ..., 10000`)? Does the B-tree become unbalanced like a binary search tree?**
   - *A:* "No. Unlike a binary search tree, a B-tree grows upward only when the root splits. Even on sorted input, every leaf remains at the exact same depth, and every page outside the root keeps at least $n$ keys—around 50% fill factor."
4. **Q: Why can the root have only 1 key while other pages must have at least $n = 2$ keys?**
   - *A:* "When the root splits, a brand-new root is created holding only the single promoted median key and 2 children. Allowing 1 key in the root is necessary for the tree to grow in height cleanly."
5. **Q: What is the difference between a B-tree and a B+-tree (used by PostgreSQL)?**
   - *A:* "In a B-tree (what we implemented, following slides 16–24), keys and records can live in internal pages as well as leaves. In a B+-tree, all data records live in linked leaf pages, internal pages only hold routing keys, and range scans follow the leaf linked list."
6. **Q: How does `verifier_proprietes()` prove that your tree is really a valid B-tree?**
   - *A:* "It checks five invariants recursively: (1) keys strictly increasing in every page, (2) key count in `[n, 2n]` outside the root and `[1, 2n]` for a non-empty root, (3) `len(enfants) == len(cles) + 1` on internal pages and `0` on leaves, (4) every key in a subtree lies strictly between its parent bounding keys `(min_key, max_key)`, and (5) all leaves have the exact same depth."
7. **Q: Why did you choose `n = 2` initially, and what changes when you increase `n` to `16` or `32`?**
   - *A:* "Order `n = 2` matches the course slides and makes splits frequent, which is great for testing and visualization. Increasing `n` reduces tree height and page count, which lowers disk I/O in real DBMSs, at the cost of scanning more keys inside each page."
8. **Q: What would you change to also support deletion?**
   - *A:* "Following slides 25–38: if deleting from an internal page, replace the key with its in-order predecessor or successor from a leaf; then if a page drops below $n$ keys, borrow a key from an adjacent sibling with $> n$ keys (redistribution via the parent separator), or merge two sibling pages with the parent separator."
