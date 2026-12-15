SELECT
    id_agendamento,
    saldo_devedor
FROM {{ ref('fct_agendamentos') }}
WHERE saldo_devedor < 0