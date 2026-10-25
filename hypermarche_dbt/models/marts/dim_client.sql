-- Dimension Client. Grain : code client.
-- Justification (profilage) : un code client a toujours le même nom et le même segment.

select distinct
    {{ dbt_utils.generate_surrogate_key(['code_client']) }} as client_sk,
    code_client,
    nom_client,
    segment
from {{ ref('stg_ventes') }}
