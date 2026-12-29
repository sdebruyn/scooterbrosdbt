{#-
    The schema is the layer folder: cleansed, base, or curated. Every target except prod puts its own schema in front, such as usr_<user>_curated.
-#}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- set folders = node.path.replace("\\", "/").split("/")[:-1] if node is not none and node.path else [] -%}
    {%- set layer_schema = custom_schema_name -%}
    {%- if layer_schema is none and folders | length > 0 and folders[0] in ["cleansed", "base", "curated"] -%}
        {%- set layer_schema = folders[0] -%}
    {%- endif -%}

    {%- if layer_schema is none -%}
        {{ target.schema }}
    {%- elif target.name == "prod" -%}
        {{ layer_schema | trim }}
    {%- else -%}
        {{ target.schema }}_{{ layer_schema | trim }}
    {%- endif -%}
{%- endmacro %}
