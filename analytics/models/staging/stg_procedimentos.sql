-- SOURCES
WITH source AS (
    SELECT
        *
    FROM
        {{ ref('raw_procedimentos') }}
),

-- RENAMED
renamed AS (
    SELECT 
        id_procedimento,
        nome_procedimento,
        id_especialidade,
        valor_tabela
    FROM
        source
)

-- SELECT
SELECT *
FROM renamed