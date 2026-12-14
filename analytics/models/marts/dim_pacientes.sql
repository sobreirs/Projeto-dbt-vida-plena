-- INTERMEDIATE
WITH int_agendamentos_enriquecidos AS (
    SELECT 
        *
    FROM
        {{ ref('int_agendamentos_enriquecidos') }}
),

convenios AS (
    SELECT
        *
    FROM
        {{ ref('stg_convenios') }}
),

pacientes AS (
    SELECT 
        pac.*,
        conv.nome_convenio AS nome_convenio
    FROM
        {{ ref('stg_pacientes') }} AS pac
    INNER JOIN convenios AS conv
        ON conv.id_convenio = pac.id_convenio
),

indicadores_pacientes AS (
    SELECT
        id_paciente,

        COUNT(*) FILTER (
            WHERE status_agendamento = 'realizada'
        ) AS qtd_atendimentos_realizados,

        SUM(valor_pago) AS valor_total_pago,

        MAX(data_agendamento) FILTER (
            WHERE status_agendamento = 'realizada'
        ) AS data_ultimo_atendimento

    FROM int_agendamentos_enriquecidos
    GROUP BY id_paciente
),

-- DIM Pacientes
dim_pacientes AS (
    SELECT
        -- PACIENTE
        pac.id_paciente,
        pac.nome_paciente,
        pac.cpf,
        pac.sexo,
        pac.cidade,
        pac.nome_convenio,
        pac.data_nascimento,

        -- IDADE
        CASE
            WHEN pac.data_nascimento IS NULL THEN NULL
            ELSE EXTRACT(
                YEAR FROM AGE(
                    TO_DATE('{{ var("data_referencia") }}', 'YYYY-MM-DD'),
                    pac.data_nascimento
                )
            )::INT
        END AS idade,

        -- INDICADORES
        COALESCE(ind.qtd_atendimentos_realizados, 0) AS qtd_atendimentos_realizados,
        COALESCE(ind.valor_total_pago, 0) AS valor_total_pago,
        ind.data_ultimo_atendimento

    FROM pacientes AS pac

    LEFT JOIN indicadores_pacientes AS ind
        ON pac.id_paciente = ind.id_paciente
),

pacientes_classificados AS (
    SELECT
        *,
        CASE
            WHEN data_nascimento IS NULL THEN 'nao_informada'
            WHEN idade < 18 THEN 'menor_18'
            WHEN idade BETWEEN 18 AND 39 THEN '18_39'
            WHEN idade BETWEEN 40 AND 59 THEN '40_59'
            ELSE '60_mais'
        END AS faixa_etaria
    FROM dim_pacientes
)

-- SELECT
SELECT 
    *
FROM 
    pacientes_classificados