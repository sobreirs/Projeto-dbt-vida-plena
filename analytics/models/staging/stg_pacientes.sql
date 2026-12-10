-- SOURCES
WITH sources AS (
    SELECT 
        *
    FROM 
        {{ source('clinica_origem', 'pacientes') }}
),

-- RENAMED
renamed AS (
    SELECT
        id_paciente,
        
        INITCAP(nome_paciente) AS nome_paciente,

        {{ somente_numeros('cpf') }} AS cpf,

        UPPER(sexo) AS sexo,
        data_nascimento,
        INITCAP(cidade) AS cidade,

        COALESCE(id_convenio, 1) AS id_convenio,

        data_cadastro
    FROM
        sources
)

-- SELECT
SELECT *
FROM renamed