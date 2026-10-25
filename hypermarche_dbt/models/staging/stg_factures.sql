-- Staging des factures : empile les 5 seeds annuels (2022 à 2026).
-- Une ligne = une facture = une commande facturée.

{% set annees = range(2022, 2027) %}

with factures as (

    {% for annee in annees %}
    select
        trim("Ref Commande") as ref_commande,
        "Année Facture" as annee_facture,
        {{ excel_serial_to_date('"Date Facture"') }} as date_facture,
        'raw_factures_{{ annee }}' as fichier_source
    from {{ ref('raw_factures_' ~ annee) }}
    {% if not loop.last %}union all{% endif %}
    {% endfor %}

)

select * from factures
