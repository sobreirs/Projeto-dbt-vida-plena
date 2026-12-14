-- INTERMEDIATE
WITH int_agendamentos_enriquecidos AS (
    SELECT 
        *
    FROM
        {{ ref('int_agendamentos_enriquecidos') }}
),

especialidades AS (
    SELECT
        *
    FROM
        {{ ref('stg_especialidades') }}
),

medicos AS (
    SELECT
        med.*,
        esp.nome_especialidade AS nome_especialidade
    FROM
        {{ ref('stg_medicos') }} AS med
    INNER JOIN especialidades AS esp
        ON med.id_especialidade = esp.id_especialidade
),

indicadores_medico AS (
    SELECT
        id_medico,

        COUNT(*) FILTER (
            WHERE status_agendamento = 'realizada'
        ) AS qtd_realizadas,

        COUNT(*) FILTER (
            WHERE status_agendamento = 'faltou'
        ) AS qtd_faltas,

        SUM(valor_pago) AS receita_recebida
    FROM
        int_agendamentos_enriquecidos
    GROUP BY
        id_medico
),

-- DIM MÉDICOS
dim_medicos AS (
    SELECT
        -- MÉDICO
        med.id_medico,
        med.nome_medico,
        med.crm,
        med.nome_especialidade,
        med.ativo,

        -- INDICADORES
        COALESCE(ind.qtd_realizadas, 0) AS qtd_realizadas,
        COALESCE(ind.qtd_faltas, 0) AS qtd_faltas,
        
        -- TAXA FALTA
        ROUND(
                COALESCE(ind.qtd_faltas, 0)::NUMERIC /
                NULLIF(
                    COALESCE(ind.qtd_realizadas, 0) +
                    COALESCE(ind.qtd_faltas, 0),
                    0
                ) * 100,
                2
            ) AS taxa_falta,

        COALESCE(ind.receita_recebida, 0) AS receita_recebida

    FROM
        medicos AS med
    
    LEFT JOIN indicadores_medico AS ind
        ON ind.id_medico = med.id_medico
)

-- SELECT
SELECT
    *
FROM
    dim_medicos