# TP_HYPERMARCHE
Ce projet consiste à créer un pipeline ELT avec dbt et PostgreSQL pour transformer les données d’un hypermarché issues de fichiers Excel et CSV. Les données sont nettoyées, organisées et structurées en un modèle en étoile, puis testées et documentées avant d’être exploitées dans un rapport Power BI pour faciliter l’analyse.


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
python ../scripts/convertir_sources_en_seeds.py   # depuis ce dossier, si les seeds ne sont pas déjà générés
dbt deps # installe dbt_utils
dbt debug # vérifie la connexion
dbt build # seeds + modèles + tests, dans l'ordre du DAG
dbt docs generate # documentation
dbt docs serve # site de documentation + lineage graph
```

Les réponses aux questions de l'énoncé sont dans [REPONSES.md](REPONSES.md).
