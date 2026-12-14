-- 2. Qual foi a receita recebida por mês? (janeiro a junho de 2026, pelo mês do agendamento)
SELECT
    EXTRACT(MONTH FROM data_agendamento) AS mes,
    SUM(valor_pago) AS total_receita_recebida_mes
FROM 
    {{ ref('fct_agendamentos') }}
WHERE data_agendamento >= '2026-01-01'
  AND data_agendamento < '2026-07-01'
GROUP BY 
    mes
ORDER BY 
    mes;