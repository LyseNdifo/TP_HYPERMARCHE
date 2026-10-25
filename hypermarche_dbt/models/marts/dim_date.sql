-- Dimension Date. Grain : jour.
-- Bornes paramétrées dans dbt_project.yml (vars date_debut_calendrier / date_fin_calendrier).
-- date_spine exclut la date de fin : on ajoute donc un jour.

with jours as (

    {{ dbt_utils.date_spine(
        datepart = "day",
        start_date = "cast('" ~ var('date_debut_calendrier') ~ "' as date)",
        end_date = "cast('" ~ var('date_fin_calendrier') ~ "' as date) + interval '1 day'"
    ) }}

),

base as (

    select cast(date_day as date) as date
    from jours

)

select
    cast(to_char(date, 'YYYYMMDD') as integer) as date_key,
    date,
    extract(year from date)::int as annee,
    case when extract(month from date) <= 6 then 1 else 2 end as semestre,
    'S' || case when extract(month from date) <= 6 then 1 else 2 end
        || ' ' || extract(year from date)::int as libelle_semestre,
    extract(quarter from date)::int as trimestre,
    'T' || extract(quarter from date)::int || ' ' || extract(year from date)::int as libelle_trimestre,
    extract(month from date)::int as mois,
    case extract(month from date)::int
        when 1 then 'Janvier' when 2 then 'Février' when 3 then 'Mars'
        when 4 then 'Avril' when 5 then 'Mai' when 6 then 'Juin'
        when 7 then 'Juillet' when 8 then 'Août' when 9 then 'Septembre'
        when 10 then 'Octobre' when 11 then 'Novembre' when 12 then 'Décembre'
    end as nom_mois,
    to_char(date, 'YYYY-MM') as annee_mois,
    extract(week from date)::int as semaine_iso,
    extract(isoyear from date)::int as annee_iso,
    extract(day from date)::int as jour,
    extract(isodow from date)::int as jour_semaine,
    case extract(isodow from date)::int
        when 1 then 'Lundi' when 2 then 'Mardi'  when 3 then 'Mercredi'
        when 4 then 'Jeudi' when 5 then 'Vendredi'
        when 6 then 'Samedi' when 7 then 'Dimanche'
    end as nom_jour,
    case when extract(isodow from date) in (6, 7) then 1 else 0 end as est_week_end
from base
