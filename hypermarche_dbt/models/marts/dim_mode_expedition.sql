-- Dimension Mode d'expédition. Grain : mode d'expédition (4 valeurs).
-- ordre_tri : du plus rapide au plus lent (délai moyen mesuré :
-- Le même jour 5,15 j < Prioritaire 5,51 j < J+2 5,73 j < Tarif normal 6,16 j).
-- Sans lui, Power BI trierait par ordre alphabétique.

with modes as (

    select distinct mode_expedition
    from {{ ref('stg_ventes') }}

)

select
    {{ dbt_utils.generate_surrogate_key(['mode_expedition']) }} as mode_expedition_sk,
    mode_expedition,
    case mode_expedition
        when 'Le même jour' then 1
        when 'Prioritaire'  then 2
        when 'J+2' then 3
        when 'Tarif normal' then 4
        else 99
    end as ordre_tri
from modes
