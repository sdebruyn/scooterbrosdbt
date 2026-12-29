{#-
    `dbt run-operation` rolls back what a macro did unless the macro commits, and the version of dbt-fabric does not commit.
-#}
{% macro fabric__drop_schemas_by_prefixes(prefixes) -%}
    {%- do dbt.fabric__drop_schemas_by_prefixes(prefixes) -%}
    {%- do adapter.commit() -%}
{%- endmacro %}
