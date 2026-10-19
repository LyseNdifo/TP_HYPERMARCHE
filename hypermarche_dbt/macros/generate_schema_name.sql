{% macro generate_schema_name(custom_schema_name, node) -%}
    {#- Si un schéma personnalisé est défini (+schema), on l'utilise tel quel,
        sinon on retombe sur le schéma par défaut du profil (target.schema). -#}
    {%- if custom_schema_name is none -%}
        {{ target.schema }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}
