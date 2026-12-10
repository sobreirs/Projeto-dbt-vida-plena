-- SOURCES
WITH sources AS (
    SELECT
        *
    FROM
        {{ source('clinica_origem', 'pagamentos') }}
),

-- RENAMED
renamed AS (
    SELECT
        id_pagamento,
        id_agendamento,
        valor_pago,
        forma_pagamento,
        data_pagamento
    FROM
        sources
)

-- SELECT
SELECT *
FROM renamed