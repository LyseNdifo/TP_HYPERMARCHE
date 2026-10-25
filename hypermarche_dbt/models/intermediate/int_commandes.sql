-- Intermediate : une ligne par référence de commande.
-- 1) agrégation des ventes au grain commande
-- 2) LEFT JOIN des retours (une commande peut ne pas être retournée)
-- 3) LEFT JOIN des factures (une commande peut ne pas être facturée)

with ventes_par_commande as (

    select
        ref_commande,
        count(*) as nb_lignes,
        sum(montant_ventes) as montant_commande,
        min(date_commande) as date_premiere_ligne
    from {{ ref('stg_ventes') }}
    group by ref_commande

),

retours as (

    select * from {{ ref('stg_retours') }}

),

factures as (

    select * from {{ ref('stg_factures') }}

)

select
    c.ref_commande,
    c.nb_lignes,
    c.montant_commande,
    c.date_premiere_ligne,

    -- Retour
    coalesce(r.est_retournee, false) as est_retournee,
    case when r.est_retournee then 'Retournée' else 'Non retournée' end as statut_retour,
    coalesce(r.motif_retour, 'Sans retour') as motif_retour,

    -- Facturation
    f.date_facture,
    f.annee_facture,
    (f.ref_commande is not null) as est_facturee,
    case when f.ref_commande is not null then 'Facturée' else 'Non facturée' end as statut_facturation

from ventes_par_commande c
left join retours  r on r.ref_commande = c.ref_commande
left join factures f on f.ref_commande = c.ref_commande
