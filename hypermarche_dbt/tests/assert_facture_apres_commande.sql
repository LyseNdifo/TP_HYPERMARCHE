-- Test singulier : aucune facture ne doit être antérieure à la commande.
-- Renvoie les lignes de vente dont la date de facture précède la date de commande.

select
    vente_sk,
    ref_commande,
    date_commande,
    date_facture
from {{ ref('fct_ventes') }}
where date_facture is not null
  and date_facture < date_commande
