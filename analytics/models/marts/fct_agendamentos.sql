-- INTERMEDIATE
WITH int_agendamentos_enriquecidos AS (
    SELECT 
        *
    FROM {{ ref('int_agendamentos_enriquecidos') }}
),

-- FATO
fct_agendamentos AS (
    SELECT
        id_agendamento,
        id_paciente,
        id_medico,
        id_especialidade,
        id_convenio,
        data_agendamento,
        status_agendamento,
        valor_cobrado,
        valor_pago,
        (valor_cobrado - valor_pago) AS saldo_devedor
    FROM
        int_agendamentos_enriquecidos 
)

-- SELECT
SELECT
    *
FROM
    fct_agendamentos