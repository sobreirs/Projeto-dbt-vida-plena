-- MODELO STAGING
WITH pacientes AS (
    SELECT *
    FROM {{ ref('stg_pacientes') }}
),

medicos AS (
    SELECT *
    FROM {{ ref('stg_medicos') }}
),

agendamentos AS (
    SELECT *
    FROM {{ ref('stg_agendamentos') }}
),

especialidades AS (
    SELECT *
    FROM {{ ref('stg_especialidades') }}
),

procedimentos AS (
    SELECT *
    FROM {{ ref('stg_procedimentos') }}
),

convenios AS (
    SELECT *
    FROM {{ ref('stg_convenios') }}
),

pagamentos_agregados AS (
    SELECT
        id_agendamento,
        SUM(valor_pago) AS valor_pago
    FROM {{ ref('stg_pagamentos') }}
    GROUP BY id_agendamento
),

-- ENRIQUECIMENTO
int_agendamentos_enriquecidos AS (
    SELECT
        -- AGENDAMENTO
        agd.id_agendamento,
        agd.data_agendamento,
        agd.status AS status_agendamento,

        -- PACIENTE
        pac.id_paciente,
        pac.nome_paciente,
        pac.sexo AS sexo_paciente,
        pac.cidade AS cidade_paciente,

        -- MEDICO
        med.id_medico,
        med.nome_medico,

        -- ESPECIALIDADE
        esp.id_especialidade,
        esp.nome_especialidade,

        -- PROCEDIMENTO
        proc.id_procedimento,
        proc.nome_procedimento,

        -- CONVENIO
        conv.id_convenio,
        conv.nome_convenio,

        -- VALORES
        CASE
            WHEN agd.status = 'realizada'
                THEN (
                    proc.valor_tabela
                    * COALESCE(conv.percentual_tabela, 100)
                ) / 100.0
            ELSE 0
        END AS valor_cobrado,

        CASE
            WHEN agd.status = 'realizada'
                THEN COALESCE(pag.valor_pago, 0)
            ELSE 0
        END AS valor_pago

    FROM agendamentos AS agd

    LEFT JOIN pacientes AS pac
        ON pac.id_paciente = agd.id_paciente

    LEFT JOIN medicos AS med
        ON med.id_medico = agd.id_medico

    LEFT JOIN especialidades AS esp
        ON esp.id_especialidade = med.id_especialidade

    LEFT JOIN procedimentos AS proc
        ON proc.id_procedimento = agd.id_procedimento

    LEFT JOIN convenios AS conv
        ON conv.id_convenio = pac.id_convenio

    LEFT JOIN pagamentos_agregados AS pag
        ON agd.id_agendamento = pag.id_agendamento
)

SELECT *
FROM int_agendamentos_enriquecidos