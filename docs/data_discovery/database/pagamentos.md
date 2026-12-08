
# Data Discovery — Pagamentos

**Projeto:** Vida Plena  
**Tabela de origem:** `clinica_origem.pagamentos`

## 1. Visão geral

**Quantidade de registros:** 250  
**Quantidade de colunas:** 5  
**Período dos dados:** 05/01/2026 a 20/07/2026
**Granularidade:** 1 pagamento por linha

**Observações:**

**Chave primária (PK):**
- Coluna(s): id_pagamento

**Chave estrangeira (FK):**
- Coluna(s): id_agendamento
- Tabela de referência: agendamentos
- Coluna referenciada: id_agendamento

## 2. Inconsistências encontradas

**Inconsistência 1:**

- Coluna: forma_pagamento
- Problema: Nomes digitados de diversas formas
- Quantidade de registros:
- Observações:

## 3. Possíveis tratamentos

- Padronizar a coluna forma_pagamento para os dados ficarem legíveis 