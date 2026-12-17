# TP_HYPERMARCHE
Ce projet consiste à créer un pipeline ELT avec dbt et PostgreSQL pour transformer les données d’un hypermarché issues de fichiers Excel et CSV. Les données sont nettoyées, organisées et structurées en un modèle en étoile, puis testées et documentées avant d’être exploitées dans un rapport Power BI pour faciliter l’analyse.

## Données sources

Le projet s'appuie sur un jeu de données pédagogique fourni par l'organisme de formation [BIAL-X](https://www.bial-x.com/), dans le cadre du cours « Analyse en ligne et visualisation des données » du Master 2 BI&A de l'Université Lumière Lyon 2. Il décrit l'activité d'une chaîne d'hypermarchés en Europe de 2022 à 2026.

| Fichier | Contenu | Volume |
|---|---|---|
| `Hypermarché.xlsx` (onglet *Achats*) | Ventes : une ligne par ligne de commande (client, produit, point de vente, dates, montant, quantité, remise, profit) | 13 332 lignes · 21 colonnes |
| `Retours.csv` | Commandes retournées et motif du retour | 293 lignes |
| `Factures/Factures_2022.xlsx` … `Factures_2026.xlsx` | Une facture par commande, un fichier par année | 5 504 factures |
| [calendrier-365.fr](https://www.calendrier-365.fr/jours-feries/) | Jours fériés français 2022-2027, récupérés automatiquement par Power Query (requête web paramétrée) | ≈ 11 jours fériés par an |

**Axes d'analyse disponibles :** commande, client (segment), produit (catégorie, sous-catégorie), point de vente (ville, région, pays, zone géographique), dates (commande, expédition, facturation).

**Particularités techniques des sources :**
- les fichiers Excel ont été convertis en CSV par un script Python (`scripts/convertir_sources_en_seeds.py`), sans aucune règle métier, puis chargés avec `dbt seed` ;
- `Retours.csv` est encodé en Windows-1252 avec un séparateur point-virgule ;
- les dates de facture sont stockées sous forme de numéro de série Excel (ex. 44926 = 31/12/2022).

**Anomalies volontaires détectées lors du profilage** (détail dans [REPONSES.md](hypermarche_dbt/REPONSES.md)) :
- « ID ligne » non unique : la clé retenue est le couple (ID ligne, référence de commande) ;
- références de commande réutilisées pour plusieurs clients et plusieurs dates ;
- 26 codes produit portant deux libellés différents ;
- villes homonymes (Valence en France et en Espagne, Halle et Langen en Allemagne) ;
- libellés de sous-catégorie non homogènes (« scolaire » / « Scolaire ») ;
- 4 retours et 1 facture sans commande correspondante ;
- 596 commandes non facturées ;
- 159 lignes avec une date de chargement antérieure à la date de commande.

## Architecture (médaillon)

| Couche | Schéma | Matérialisation | Contenu |
|---|---|---|---|
| Raw (Bronze) | `raw` | table (dbt seed) | 7 seeds : achats, retours, factures 2022 à 2026 |
| Staging (Silver) | `staging` | view | stg_ventes, stg_retours, stg_factures |
| Intermediate (Silver) | `intermediate` | view | int_commandes (1 ligne par commande) |
| Marts (Gold) | `marts` | table | fct_ventes + 6 dimensions (étoile) |

## Lancer le projet

Prérequis : PostgreSQL avec une base `hypermarche`, et un profil `hypermarche` dans
`~/.dbt/profiles.yml`.

```bash
python scripts/convertir_sources_en_seeds.py   # depuis la racine, génère les seeds
cd hypermarche_dbt
dbt deps # installe dbt_utils
dbt debug # vérifie la connexion
dbt build # seeds + modèles + tests, dans l'ordre du DAG
dbt docs generate # documentation
dbt docs serve # site de documentation + lineage graph
```
Les fichiers sources doivent être placés dans un dossier `Données_source/` à la racine.

Les réponses aux questions de l'énoncé sont dans [REPONSES.md](hypermarche_dbt/REPONSES.md).

Le rapport Power BI est consultable en PDF : [Rapport Power BI (PDF)](hypermarche_dbt/livrables/tp_hypermarche_pbi.pdf).