# Provenance et structure du jeu de données (Partie I)

## Provenance officielle

- **Nom du jeu de données** : Base officielle des codes postaux (`laposte-hexasmal`)
- **Producteur** : La Poste
- **Plateforme publique** : [data.gouv.fr — Base officielle des codes postaux](https://www.data.gouv.fr/datasets/base-officielle-des-codes-postaux)
- **URL de téléchargement direct (CSV)** : `https://data.laposte.fr/data-fair/api/v1/datasets/laposte-hexasmal/raw`
- **Licence** : Licence Ouverte / Open Licence v2.0 (`lov2`, Etalab)
- **Dernière mise à jour source** : `2026-11-17T14:51:09+00:00`
- **Fichier local** : `codes_postaux_france.csv`
- **Taille** : `1 555 485` octets (~1,48 Mo)
- **Empreinte SHA-256** : `f921ac020ca3b9efebd8f0d01782555fb70d63d1ae36535109c67e4a74bd6e22`

## Caractéristiques mesurées

- **Encodage** : `cp1252` (accents présents dans `Libellé_d_acheminement`)
- **Séparateur** : `;`
- **Nombre exact d'enregistrements** : **39 192** (seuil minimal exigé : 10 000)
- **Nombre de colonnes** : 5

| Colonne | Valeurs non vides | Valeurs distinctes | Exemple |
|---|---:|---:|---|
| `#Code_commune_INSEE` | 39 192 | **35 007** | `54395` (Nancy) |
| `Nom_de_la_commune` | 39 192 | 32 715 | `NANCY` |
| `Code_postal` | 39 192 | 6 328 | `54000` |
| `Libellé_d_acheminement` | 39 192 | 32 861 | `NANCY` |
| `Ligne_5` | 4 804 | 4 548 | *(souvent vide, ou commune déléguée)* |

## Contrôles de cohérence exécutés

- Lignes malformées ou colonnes manquantes (`None`) : **0**
- Valeurs vides sur `#Code_commune_INSEE` : **0**
- Valeurs vides sur `Code_postal` : **0**
- Clés INSEE associées à plusieurs enregistrements : **2 298** (maximum : **22 enregistrements** pour `14371` ; Nancy `54395` : `54000`, `54100` ; Metz `57463` : `57000`, `57050`, `57070`).
