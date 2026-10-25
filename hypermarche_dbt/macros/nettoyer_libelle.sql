{#-
    Nettoie un libellé texte :
      1. trim + remplacement des espaces multiples par un seul espace ;
      2. première lettre en majuscule, le reste en minuscules.
    Exemple : '  scolaire ' -> 'Scolaire'
-#}
{% macro nettoyer_libelle(colonne) -%}
    (
        upper(left(regexp_replace(trim({{ colonne }}), '\s+', ' ', 'g'), 1))
        || lower(substr(regexp_replace(trim({{ colonne }}), '\s+', ' ', 'g'), 2))
    )
{%- endmacro %}
