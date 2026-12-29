{#-
    dbt-fabric looks up which views use a view before it drops it. When threads replace views at the same time, that lookup in the system
    views runs into the locks of the other transactions and Fabric reports a deadlock. Nothing refers to the temporary and backup relations
    of dbt, so those are dropped without the lookup.
-#}
{% macro fabric__get_drop_sql(relation) -%}
    {%- if "__dbt_" in relation.identifier -%}
        {{ get_use_database_sql(relation.database) }}
        exec('drop {{ relation.type }} if exists {{ relation.include(database=False) }};');
    {%- else -%}
        {{ dbt.fabric__get_drop_sql(relation) }}
    {%- endif -%}
{%- endmacro %}
