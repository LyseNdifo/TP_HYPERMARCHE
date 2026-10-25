-- Staging des ventes : une ligne = une ligne de commande (grain de la source).
-- Rôle : renommer en snake_case, typer, nettoyer. Aucune jointure.

with source as (

    select * from {{ ref('raw_hypermarche_achats') }}

),

renomme as (

    select
        "ID ligne" as id_ligne,
        trim("Ref Commande") as ref_commande,
        "Date de commande" as date_commande,
        trim("Mode d'expédition") as mode_expedition,
        "Date d'expédition" as date_expedition,
        to_date("Date chargement", 'YYYYMMDD')  as date_chargement,
        trim("Code Client") as code_client,
        trim("Nom du client") as nom_client,
        trim("Segment") as segment,
        trim("Ville") as ville,
        trim("Région") as region,
        trim("Pays") as pays,
        trim("Zone géographique") as zone_geographique,
        trim("Code Produit")  as code_produit,
        {{ nettoyer_libelle('"Catégorie"') }} as categorie,
        {{ nettoyer_libelle('"Sous-catégorie"') }} as sous_categorie,
        trim("Nom du produit") as nom_produit,
        "Montant des ventes" as montant_ventes,
        "Quantité" as quantite,
        "Remise" as taux_remise,
        "Profit" as profit
    from source

)

select
    -- Clé technique : clé naturelle trouvée au profilage
    -- "ID ligne" seul n'est pas unique, le couple (ID ligne, Ref Commande) l'est.
    {{ dbt_utils.generate_surrogate_key(['id_ligne', 'ref_commande']) }} as vente_sk,
    *,
    extract(year from date_commande)::int as annee_commande,
    -- Anomalie : la ligne aurait été chargée avant d'avoir été commandée
    (date_chargement < date_commande) as est_anomalie_chargement
from renomme
