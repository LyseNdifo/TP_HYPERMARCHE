-- Test singulier : réconciliation source <-> table de faits.
-- Renvoie une ligne (= échec) si le nombre de lignes ou le CA diffère
-- entre raw_hypermarche_achats et fct_ventes.

with source as (

    select count(*) as nb_lignes, round(sum("Montant des ventes"), 2) as ca
    from {{ ref('raw_hypermarche_achats') }}

),

faits as (

    select count(*) as nb_lignes, round(sum(montant_ventes), 2) as ca
    from {{ ref('fct_ventes') }}

)

select
    source.nb_lignes as nb_lignes_source,
    faits.nb_lignes  as nb_lignes_faits,
    source.ca as ca_source,
    faits.ca as ca_faits
from source cross join faits
where source.nb_lignes <> faits.nb_lignes
   or source.ca <> faits.ca
