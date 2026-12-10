{% macro somente_numeros(coluna) %}

    REGEXP_REPLACE({{ coluna }}, '[^0-9]', '', 'g')

{% endmacro %}