{#-
    Convertit un numéro de série Excel (nombre de jours) en date.
    Origine Excel : 30/12/1899 (le jour 1 = 31/12/1899, à cause d'un bug
    historique de Lotus 1-2-3 sur l'année 1900 qu'Excel a reproduit).
    Exemple : 44926 -> 2022-12-31
-#}
{% macro excel_serial_to_date(colonne) -%}
    (date '1899-12-30' + cast({{ colonne }} as integer))
{%- endmacro %}
