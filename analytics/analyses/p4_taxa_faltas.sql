-- 4. Qual a taxa de falta geral e qual especialidade tem a maior taxa de falta?
WITH taxa_geral AS (
    SELECT
        'GERAL' AS indicador,
        ROUND(
            SUM(qtd_faltas)::NUMERIC /
            NULLIF(SUM(qtd_realizadas) + SUM(qtd_faltas), 0) * 100,
            2
        ) AS taxa_falta
    FROM {{ ref('dim_medico') }}
),

taxa_especialidade AS (
    SELECT
        nome_especialidade AS indicador,
        ROUND(
            SUM(qtd_faltas)::NUMERIC /
            NULLIF(SUM(qtd_realizadas) + SUM(qtd_faltas), 0) * 100,
            2
        ) AS taxa_falta
    FROM {{ ref('dim_medico') }}
    GROUP BY nome_especialidade
    ORDER BY taxa_falta DESC
    LIMIT 1
)

SELECT * FROM taxa_geral

UNION ALL

SELECT * FROM taxa_especialidade