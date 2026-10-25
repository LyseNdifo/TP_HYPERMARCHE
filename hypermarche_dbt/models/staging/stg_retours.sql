-- Staging des retours : une ligne = une commande retournée.

with source as (

    select * from {{ ref('raw_retours') }}

),

renomme as (

    select
        trim("NUM_COMMANDE") as ref_commande,
        (upper(trim("RETOURNE")) = 'OUI') as est_retournee,
        -- Correction de la faute de frappe puis harmonisation de la casse
        replace(trim("MOTIF"), 'déféctueux', 'défectueux') as motif_brut
    from source

)

select
    ref_commande,
    est_retournee,
    {{ nettoyer_libelle('motif_brut') }} as motif_retour
from renomme
