-- 8. Quantos pacientes cadastrados nunca tiveram um atendimento realizado?
SELECT
    COUNT(*) AS qtd_pacientes_sem_atendimento
FROM {{ ref('dim_pacientes') }} AS pac
WHERE NOT EXISTS (
    SELECT 1
    FROM {{ ref('fct_agendamentos') }} AS agd
    WHERE agd.id_paciente = pac.id_paciente
      AND agd.status_agendamento = 'realizada'
);