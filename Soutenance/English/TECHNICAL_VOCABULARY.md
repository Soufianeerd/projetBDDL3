# Technical Vocabulary & Pronunciation Guide (EN / FR)

A focused reference for presenting both parts of the Database Project fluently in English without French false friends.

---

## 1. Part I — B-trees, Algorithms & Benchmarking

| English Term | French Equivalent | Pronunciation Hint | Example Sentence for the Defense |
|---|---|---|---|
| **B-tree** | B-arbre | *BEE-tree* | *"A B-tree of order $n$ is a self-balancing multi-way search tree."* |
| **Order $n$** | Ordre $n$ | *OR-der en* | *"By default, our B-tree uses order $n = 2$."* |
| **Root / Root node** | Racine | *root* | *"Height increases only when the root itself splits."* |
| **Leaf / Leaves** | Feuille / Feuilles | *leef / leevz* | *"All leaves always stay at the exact same depth."* |
| **Internal node / page** | Nœud / Page interne | *in-TER-nal nohd* | *"An internal page with $x$ keys has $x + 1$ child pointers."* |
| **Key** | Clé | *kee* | *"We chose the INSEE code as the index key."* |
| **Record** | Enregistrement | *REK-ord* (noun) | *"The CSV file contains 39,192 records."* |
| **Duplicate key** | Clé répétée / doublon | *DOO-pli-kit kee* | *"Each key points to a list of records to preserve duplicate keys."* |
| **Overflow** | Débordement | *OH-ver-floh* | *"When a page reaches $2n + 1$ keys, an overflow occurs."* |
| **Split / Page splitting** | Division / Éclatement | *split* | *"Overflow triggers a split into two halves of $n$ keys."* |
| **Median key** | Clé médiane | *MEE-dee-an kee* | *"The median key at index $n$ is promoted to the parent."* |
| **Promotion** | Remontée / Promotion | *pruh-MOH-shun* | *"Median key promotion can cascade up to the root."* |
| **Underflow** | Sous-remplissage | *UN-der-floh* | *"In deletion, underflow is fixed by redistribution or merging."* |
| **Fill factor / Occupancy** | Taux de remplissage | *fil FAK-ter* | *"The measured fill factor is 50.01% due to sorted input."* |
| **Sequential scan** | Balayage séquentiel | *si-KWEN-shul skan* | *"B-tree lookup is about 678 times faster than a sequential scan."* |
| **Structural invariant** | Invariant structurel | *in-VAIR-ee-ant* | *"Our audit checks all five structural invariants automatically."* |
| **In-order traversal** | Parcours infixe / ordonné | *in-OR-der truh-VER-sul* | *"In-order traversal verifies that all 35,007 keys are strictly sorted."* |
| **Disk I/O** | Entrées-sorties disque | *disk eye-OH* | *"Reducing height from 9 to 3 theoretically reduces disk I/O."* |

---

## 2. Part II — Entity-Relationship, Relational Model & Normalization

| English Term | French Equivalent | Pronunciation Hint | Example Sentence for the Defense |
|---|---|---|---|
| **Entity-relationship model** | Modèle Entité-Association | *EN-ti-tee ri-LAY-shun-ship* | *"Our entity-relationship model has 16 entities and 26 relationships."* |
| **Cardinality** | Cardinalité | *kar-di-NAL-i-tee* | *"Cardinality `(24,n)` captures the 24 titulars plus substitutes."* |
| **Ternary relationship** | Association ternaire | *TER-nuh-ree* | *"`Supplee` is a ternary relationship linking `Personne` twice to `Mandat`."* |
| **Relational model** | Modèle relationnel | *ri-LAY-shun-ul* | *"We translated the diagram into 22 business relations."* |
| **Primary key** | Clé primaire | *PRY-mair-ee kee* | *"Each entity identifier becomes a primary key."* |
| **Foreign key** | Clé étrangère | *FOR-in kee* | *"Composite foreign keys guarantee both members share the same mandate."* |
| **Candidate key** | Clé candidate | *KAN-di-dayt kee* | *"`Supplee` has two candidate keys per mandate."* |
| **Superkey** | Superclé | *SOO-per-kee* | *"In BCNF, every determinant of a non-trivial FD is a superkey."* |
| **Functional dependency (FD)** | Dépendance fonctionnelle | *FUNGK-shun-ul di-PEN-den-see* | *"Omitting `id_cse` removes a transitive functional dependency."* |
| **Normalization** | Normalisation | *nor-muh-li-ZAY-shun* | *"Eighteen of our 22 business relations satisfy BCNF."* |
| **Derived attribute** | Attribut dérivé / calculable | *di-RYVD AT-ri-byoot* | *"Three tables keep a derived temporal attribute locked by SQL constraints."* |
| **Update anomaly** | Anomalie de mise à jour | *uh-NOM-uh-lee* | *"Extracting `HistoriqueGrade` prevents rank-overwrite anomalies."* |

---

## 3. Part II — PostgreSQL, Business Rules & Security

| English Term | French Equivalent | Pronunciation Hint | Example Sentence for the Defense |
|---|---|---|---|
| **Declarative constraint** | Contrainte déclarative | *di-KLAIR-uh-tiv kon-STRAYNT* | *"Declarative `CHECK` constraints validate ranks from 1 to 5."* |
| **Partial unique index** | Index d'unicité partielle | *PAR-shul yoo-NEEK IN-deks* | *"A partial unique index enforces at most one active rank per person."* |
| **Trigger** | Déclencheur | *TRIG-er* | *"PL/pgSQL triggers enforce 12/12 parity and 12-year retention."* |
| **Restricted panel** | Formation restreinte | *ri-STRIK-tid PAN-ul* | *"For `PR` positions, only the 12 `PR_DR` members review and vote."* |
| **Titular / Substitute** | Titulaire / Suppléant | *TICH-uh-ler / SUB-sti-toot* | *"Each titular member can have a substitute from the same college."* |
| **Executive board** | Bureau (Président/VP/Assesseur) | *ig-ZEK-yoo-tiv bord* | *"The executive board consists of a President, Vice-President, and Assessor."* |
| **Cascade appointment** | Affectation en cascade | *kas-KAYD uh-POYNT-ment* | *"If rank 1 refuses, the position cascades to rank 2."* |
| **Retention period** | Durée de conservation | *ri-TEN-shun PEER-ee-ud* | *"Triggers block deletion before the 12-year retention period."* |
| **Identity spoofing** | Usurpation d'identité | *SPOO-fing* | *"Non-superusers cannot spoof `session_user` via `SET ROLE`."* |
| **Fictitious dataset** | Jeu de données fictif | *fik-TISH-us DAY-tuh-set* | *"Part II was validated on a coherent fictitious dataset of 59 people."* |

---

## 4. Common False Friends (French Speakers Watch Out!)

| Trap (Do NOT say) | Say Instead | Why |
|---|---|---|
| ~~*actually*~~ for *actuellement* | **currently** | *Actually* means *en fait*. |
| ~~*sensible data*~~ for *données sensibles* | **sensitive data** | *Sensible* means *raisonnable*. |
| ~~*resume*~~ for *résumer* | **summarize** | *To resume* means *reprendre*. |
| ~~*control*~~ for *vérifier* | **check / verify / enforce** | *Control* means *piloter / maîtriser*. |
| ~~*delay*~~ for *délai* | **window / period / retention period** | *Delay* means *retard*. |
| ~~*informations / datas*~~ | **information / data** (uncountable) | Never add `-s` to *information* or *data*. |
| ~~*charge the CSV*~~ | **load the CSV** | *Charger* a file = *load*. |
| ~~*performances*~~ (plural) | **performance** (singular) | Say *"performance analysis"*, not *"performances analysis"*. |

---

## 5. Useful Oral Connectors & Transitions

- **Opening:** *"Let us start with..."*, *"First, I would like to highlight..."*
- **Moving forward:** *"Now let us turn to..."*, *"This brings us directly to..."*, *"Moving on to Part II..."*
- **Showing a diagram:** *"As you can see on the right..."*, *"In the top-right diagram..."*
- **Introducing a live demo:** *"Let me demonstrate this live in the terminal..."*
- **Contrasting theory and measurements:** *"We need to distinguish experimental results from theoretical properties..."*, *"By contrast..."*, *"However..."*
- **Handling a question:** *"That is a great question."*, *"In short, ..."*, *"To be precise, ..."*
- **Closing:** *"To conclude, ..."*, *"Thank you for your attention. I am ready to answer your questions."*
