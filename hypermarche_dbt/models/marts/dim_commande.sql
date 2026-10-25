-- Dimension Commande. Grain : référence de commande.
-- Ne contient que des attributs vraiment au niveau commande (retour, facturation).
-- Date, client et ville ne sont pas ici : une même référence peut porter
-- plusieurs clients / dates / villes (profilage) -> ils vont dans fct_ventes.

select
    {{ dbt_utils.generate_surrogate_key(['ref_commande']) }} as commande_sk,
    ref_commande,
    nb_lignes,
    est_retournee,
    statut_retour,
    motif_retour,
    est_facturee,
    statut_facturation,
    date_facture,
    annee_facture
from {{ ref('int_commandes') }}
