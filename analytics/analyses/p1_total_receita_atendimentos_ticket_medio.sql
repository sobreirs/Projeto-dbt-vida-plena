-- 1. Qual foi a receita total recebida, o número de atendimentos realizados e o ticket médio?
WITH indicadores AS (
    SELECT
        SUM(valor_pago) AS total_receita_recebida,

        COUNT(*) FILTER (
            WHERE status_agendamento = 'realizada'
        ) AS numero_atendimentos

    FROM {{ ref('fct_agendamentos') }}
),

indicadores_calculados AS (
    SELECT
        total_receita_recebida,
        numero_atendimentos,

        ROUND(
            total_receita_recebida / NULLIF(numero_atendimentos, 0),
            2
        ) AS ticket_medio

    FROM indicadores
)

SELECT 
    *
FROM
    indicadores_calculados