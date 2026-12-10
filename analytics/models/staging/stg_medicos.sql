-- SOURCES
WITH sources AS (
    SELECT 
        *
    FROM
        {{ source('clinica_origem', 'medicos') }}
),

-- RENAMED
renamed AS (
    SELECT 
        id_medico,
        nome_medico,
        crm,
        id_especialidade,
        ativo
    FROM
        sources
)

-- SELECT
SELECT *
FROM renamed