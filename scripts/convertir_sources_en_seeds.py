"""
Convertit les fichiers sources (Excel / CSV) en fichiers CSV "seeds" pour dbt.
Aucune règle métier ici : on recopie les données telles quelles (dbt ne sait pas lire le .xlsx).

À lancer depuis le dossier TP_HYPERMARCHE :
    python scripts/convertir_sources_en_seeds.py
"""
from pathlib import Path
import pandas as pd

RACINE = Path(__file__).resolve().parent.parent          # dossier TP_HYPERMARCHE
SOURCES = RACINE / "Données_source"
SEEDS = RACINE / "hypermarche_dbt" / "seeds"
SEEDS.mkdir(parents=True, exist_ok=True)


def ecrire(df: pd.DataFrame, nom: str) -> None:
    chemin = SEEDS / f"{nom}.csv"
    # UTF-8, séparateur virgule, dates au format ISO AAAA-MM-JJ
    df.to_csv(chemin, index=False, encoding="utf-8", date_format="%Y-%m-%d")
    print(f"{chemin.name:<32} {len(df):>6} lignes")


# 1) Achats
achats = pd.read_excel(SOURCES / "Hypermarché.xlsx", sheet_name="Achats")
ecrire(achats, "raw_hypermarche_achats")

# 2) Retours : fichier Windows (encodage cp1252) avec séparateur point-virgule
retours = pd.read_csv(SOURCES / "Retours.csv", sep=";", encoding="cp1252")
ecrire(retours, "raw_retours")

# 3) Factures : un fichier par année -> un seed par année
for annee in range(2022, 2027):
    factures = pd.read_excel(SOURCES / "Factures" / f"Factures_{annee}.xlsx")
    ecrire(factures, f"raw_factures_{annee}")
