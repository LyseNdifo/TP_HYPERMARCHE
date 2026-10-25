-- Table de faits Ventes. Grain : ligne de commande (13 332 lignes attendues).
-- Les clés étrangères sont recalculées avec la même macro et les mêmes colonnes
-- que dans les dimensions, sinon les hash ne correspondraient pas.

with ventes as (

    select * from {{ ref('stg_ventes') }}

),

commandes as (

    select * from {{ ref('int_commandes') }}

)

select
    -- Clé de la table de faits
    v.vente_sk,

    -- Dimension dégénérée (numéro de commande gardé tel quel)
    v.ref_commande,
    v.id_ligne,

    -- Clés étrangères vers les dimensions
    {{ dbt_utils.generate_surrogate_key(['v.code_client']) }} as client_sk,
    {{ dbt_utils.generate_surrogate_key(['v.code_produit', 'v.nom_produit']) }} as produit_sk,
    {{ dbt_utils.generate_surrogate_key(['v.ville', 'v.region', 'v.pays']) }}   as point_de_vente_sk,
    {{ dbt_utils.generate_surrogate_key(['v.mode_expedition']) }} as mode_expedition_sk,
    {{ dbt_utils.generate_surrogate_key(['v.ref_commande']) }} as commande_sk,

    -- Trois clés de date (format AAAAMMJJ, comme dim_date.date_key)
    cast(to_char(v.date_commande, 'YYYYMMDD') as integer) as date_commande_key,
    cast(to_char(v.date_expedition, 'YYYYMMDD') as integer) as date_expedition_key,
    cast(to_char(c.date_facture, 'YYYYMMDD') as integer) as date_facture_key,   -- NULL si non facturée

    -- Dates en clair (pratique pour les contrôles)
    v.date_commande,
    v.date_expedition,
    c.date_facture,

    -- Indicateurs
    v.quantite,
    v.montant_ventes,
    v.taux_remise,
    round(v.montant_ventes / (1 - v.taux_remise), 4) as montant_brut,
    round(v.montant_ventes / (1 - v.taux_remise) - v.montant_ventes, 4)  as montant_remise,
    v.profit,
    v.montant_ventes - v.profit as cout,
    case when c.est_retournee then v.montant_ventes else 0 end as montant_retourne,
    (v.date_expedition - v.date_commande) as delai_expedition_jours,

    -- Indicateur qualité
    v.est_anomalie_chargement

from ventes v
left join commandes c on c.ref_commande = v.ref_commande
