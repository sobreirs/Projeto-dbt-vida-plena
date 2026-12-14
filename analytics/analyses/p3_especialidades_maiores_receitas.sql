-- 3. Quais são as 3 especialidades que mais geraram receita?
WITH indicadores_especialidades AS (
    SELECT 
        agd.*,
        esp.nome_especialidade
    FROM {{ ref('fct_agendamentos') }} AS agd
    INNER JOIN {{ ref('stg_especialidades') }} AS esp
        ON esp.id_especialidade = agd.id_especialidade
),

especialidades_maiores_receitas AS (
    SELECT
        nome_especialidade,
        SUM(valor_pago) AS total_receita
    FROM indicadores_especialidades
    GROUP BY nome_especialidade
)

SELECT 
    *
FROM 
	especialidades_maiores_receitas
ORDER BY total_receita DESC
LIMIT 3
