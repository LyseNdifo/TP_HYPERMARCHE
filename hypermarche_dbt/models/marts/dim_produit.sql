-- Dimension Produit. Grain : (code produit, nom produit).
-- Justification (profilage) : 26 codes produit portent 2 libellés différents,
-- le code seul ne suffit donc pas à identifier un produit.

select distinct
    {{ dbt_utils.generate_surrogate_key(['code_produit', 'nom_produit']) }} as produit_sk,
    code_produit,
    nom_produit,
    sous_categorie,
    categorie
from {{ ref('stg_ventes') }}
