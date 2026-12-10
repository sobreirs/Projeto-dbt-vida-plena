-- SOURCES
WITH sources AS (
    SELECT
       *
    FROM
        {{ source('clinica_origem', 'agendamentos') }}
),

-- RENAMED
renamed AS (
     SELECT
        id_agendamento,
        id_paciente,
        id_medico,
        id_procedimento,
        data_agendamento,
        LOWER(TRIM(status)) AS status
    FROM
        sources
)

-- SELECT
SELECT * 
FROM renamed