-- Étape 2 : profilage des sources
-- Compiler avec :  dbt compile --select profilage_sources
-- puis exécuter le SQL de target/compiled/hypermarche_dbt/analyses/profilage_sources.sql
-- dans DBeaver, requête par requête


-- Q1. "ID ligne" est-il unique ? Sinon, quelle combinaison l'est ?
-- Résultat : 13 332 lignes, 9 902 ID distincts -> NON unique.
--            (ID ligne, Ref Commande) : 13 332 couples distincts -> unique.
select
    count(*) as nb_lignes,
    count(distinct "ID ligne") as nb_id_ligne_distincts,
    count(distinct ("ID ligne", "Ref Commande")) as nb_couples_id_ref_distincts
from {{ ref('raw_hypermarche_achats') }};


-- Q2. Un code client a-t-il toujours le même nom et le même segment ?
-- Résultat : 0 ligne -> OUI (983 clients cohérents).
select "Code Client",
       count(distinct "Nom du client") as nb_noms,
       count(distinct "Segment") as nb_segments
from {{ ref('raw_hypermarche_achats') }}
group by "Code Client"
having count(distinct "Nom du client") > 1 or count(distinct "Segment") > 1;


-- Q3. Un code produit a-t-il toujours le même libellé ? Combien de produits distincts ?
-- Résultat : 2 519 codes, 2 546 couples (code, nom), 26 codes ont 2 libellés -> NON.
select
    count(distinct "Code Produit") as nb_codes_produit,
    count(distinct ("Code Produit", "Nom du produit")) as nb_couples_code_nom
from {{ ref('raw_hypermarche_achats') }};

select "Code Produit", count(distinct "Nom du produit") as nb_libelles,
       string_agg(distinct "Nom du produit", ' | ') as libelles
from {{ ref('raw_hypermarche_achats') }}
group by "Code Produit"
having count(distinct "Nom du produit") > 1
order by "Code Produit";


-- Q4. Le nom de ville suffit-il à identifier un point de vente ?
-- Résultat : NON. Valence (France / Espagne), Halle et Langen (2 régions allemandes).
-- 1 066 villes mais 1 069 triplets (ville, région, pays).
select "Ville",
       count(distinct ("Région", "Pays")) as nb_localisations,
       string_agg(distinct "Région" || ' / ' || "Pays", ' | ') as localisations
from {{ ref('raw_hypermarche_achats') }}
group by "Ville"
having count(distinct ("Région", "Pays")) > 1;


-- Q5. Les libellés de sous-catégorie sont-ils homogènes ?
-- Résultat : NON. 'scolaire' (minuscule) coexiste avec 'Scolaire'.
select "Sous-catégorie", count(*) as nb_lignes
from {{ ref('raw_hypermarche_achats') }}
group by "Sous-catégorie"
order by lower("Sous-catégorie"), "Sous-catégorie";


-- Q6. Une "Ref Commande" correspond-elle toujours au même client et à la même date ?
-- Résultat : NON. 672 références ont plusieurs clients, 674 plusieurs dates,
-- 660 plusieurs villes (références réutilisées).
select
    count(*) filter (where nb_clients > 1) as nb_ref_multi_clients,
    count(*) filter (where nb_dates   > 1) as nb_ref_multi_dates,
    count(*) filter (where nb_villes  > 1) as nb_ref_multi_villes,
    count(*) as nb_ref_commande
from (
    select "Ref Commande",
           count(distinct "Code Client") as nb_clients,
           count(distinct "Date de commande")  as nb_dates,
           count(distinct "Ville") as nb_villes
    from {{ ref('raw_hypermarche_achats') }}
    group by "Ref Commande"
) t;


-- Q7. Sous quel format est stockée la "Date Facture" ?
-- Résultat : entier = numéro de série Excel (ex. 44926 = 31/12/2022, origine 30/12/1899).
select "Ref Commande", "Année Facture", "Date Facture",
       date '1899-12-30' + "Date Facture" as date_convertie
from {{ ref('raw_factures_2022') }}
limit 5;


-- Q8. Tous les retours et toutes les factures correspondent-ils à une commande existante ?
-- Résultat : NON. 4 retours orphelins (IT-2026-...), 1 facture orpheline (IT-2025-2019502).
select 'retour' as type, r."NUM_COMMANDE" as ref_commande
from {{ ref('raw_retours') }} r
where not exists (select 1 from {{ ref('raw_hypermarche_achats') }} a where a."Ref Commande" = r."NUM_COMMANDE")
union all
select 'facture', f."Ref Commande"
from (
    {% for annee in range(2022, 2027) %}
    select "Ref Commande" from {{ ref('raw_factures_' ~ annee) }}
    {% if not loop.last %}union all{% endif %}
    {% endfor %}
) f
where not exists (select 1 from {{ ref('raw_hypermarche_achats') }} a where a."Ref Commande" = f."Ref Commande");


-- Q9. Combien de commandes ne sont pas facturées ? Est-ce anormal ?
-- Résultat : 596 commandes non facturées, en grande majorité de 2026
-- (pas encore facturées : normal), mais quelques-unes de 2022 à 2025 (anormal).
with factures as (
    {% for annee in range(2022, 2027) %}
    select "Ref Commande" from {{ ref('raw_factures_' ~ annee) }}
    {% if not loop.last %}union all{% endif %}
    {% endfor %}
),
commandes as (
    select "Ref Commande", min(extract(year from "Date de commande"))::int as annee
    from {{ ref('raw_hypermarche_achats') }}
    group by "Ref Commande"
)
select c.annee, count(*) as nb_commandes_non_facturees
from commandes c
left join factures f on f."Ref Commande" = c."Ref Commande"
where f."Ref Commande" is null
group by rollup (c.annee)
order by c.annee;


-- Q10. Les dates d'expédition et de chargement sont-elles cohérentes avec la date de commande ?
-- Résultat : expédition jamais avant la commande (0). Chargement : 22 lignes datées 20201221
-- et 159 lignes chargées AVANT leur date de commande -> anomalies.
select
    count(*) filter (where "Date d'expédition" < "Date de commande") as nb_expedition_avant_commande,
    count(*) filter (where to_date("Date chargement", 'YYYYMMDD') < "Date de commande") as nb_chargement_avant_commande,
    count(*) filter (where "Date chargement" = '20201221') as nb_chargement_20201221
from {{ ref('raw_hypermarche_achats') }};
