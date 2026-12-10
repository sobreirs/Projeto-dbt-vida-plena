-- SOURCES
WITH source AS (
    SELECT 
        *
    FROM
        {{ ref('raw_convenios') }}
),

-- RENAMED
renamed AS (
    SELECT 
        id_convenio,
        nome_convenio,
        percentual_tabela
    FROM 
        source
)

-- SELECT
SELECT *
FROM renamed