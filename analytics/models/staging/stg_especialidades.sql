-- SOURCES
WITH source AS (
    SELECT
        *
    FROM
        {{ ref('raw_especialidades') }}
),

-- RENAMED
renamed AS (
    SELECT
        id_especialidade,
        nome_especialidade
    FROM
        source
)

-- SELECT
SELECT *
FROM renamed