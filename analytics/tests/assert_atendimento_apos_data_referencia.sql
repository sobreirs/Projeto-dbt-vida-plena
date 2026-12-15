SELECT
    id_agendamento,
    data_agendamento,
    status_agendamento
FROM {{ ref('fct_agendamentos') }}
WHERE status_agendamento = 'realizada'
  AND data_agendamento > TO_DATE(
      '{{ var("data_referencia") }}',
      'YYYY-MM-DD'
  )