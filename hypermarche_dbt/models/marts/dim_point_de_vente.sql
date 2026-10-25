-- Dimension Point de vente. Grain : (ville, région, pays).
-- Justification (profilage) : homonymes (Valence en France et en Espagne,
-- Halle et Langen dans deux régions allemandes) : la ville seule ne suffit pas.

select distinct
    {{ dbt_utils.generate_surrogate_key(['ville', 'region', 'pays']) }} as point_de_vente_sk,
    ville,
    region,
    pays,
    zone_geographique
from {{ ref('stg_ventes') }}
