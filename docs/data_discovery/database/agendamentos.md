
# Data Discovery — Agendamentos

**Projeto:** Vida Plena  
**Tabela de origem:** `clinica_origem.agendamentos`

## 1. Visão geral

**Quantidade de registros:** 336  
**Quantidade de colunas:** 6  
**Período dos dados:** 05/01/2026 a 31/07/2026
**Granularidade:** 1 agendamento por linha

**Observações:**

**Chave primária (PK):**
- Coluna(s): id_agendamento

**Chave estrangeira (FK):**
- Coluna(s): id_paciente
- Tabela de referência: pacientes
- Coluna referenciada: id_paciente

**Chave estrangeira (FK):**
- Coluna(s): id_medico
- Tabela de referência: medicos
- Coluna referenciada: id_medico

**Chave estrangeira (FK):**
- Coluna(s): id_procedimento
- Tabela de referência: raw_procedimentos
- Coluna referenciada: id_procedimento

## 2. Inconsistências encontradas

**Inconsistência 1:**

- Coluna: status
- Problema: Dados digitados com letras maisculas/minusculas
- Quantidade de registros: 336
- Observações:

## 3. Possíveis tratamentos

- Padronizar os dados em apenas uma forma de digitação