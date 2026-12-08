
# Data Discovery — Pacientes

**Projeto:** Vida Plena  
**Tabela de origem:** `clinica_origem.pacientes`

## 1. Visão geral

**Quantidade de registros:** 60  
**Quantidade de colunas:** 8
**Período dos dados:** 03/02/2025 a 24/02/2026
**Granularidade:** 1 paciente por linha

**Observações:**
Colunas com valores nulos

**Chave primária (PK):**
- Coluna(s): id_paciente

**Chave estrangeira (FK):**
- Coluna(s): id_convenio
- Tabela de referência: raw_convenios
- Coluna referenciada: id_convenio

## 2. Inconsistências encontradas

**Inconsistência 1:**

- Coluna: nome_paciente
- Problema: Nomes em maisculo/minusculo
- Quantidade de registros: 60 registros 
- Observações:

**Inconsistência 2:**

- Coluna: cpf
- Problema: Alguns CPF cadastrados com caracteres especiais e outros não
- Quantidade de registros: 60
- Observações:

**Inconsistência 3:**

- Coluna: sexo
- Problema: Sexos cadastrados com letras minuscula/maisculas
- Quantidade de registros: 60
- Observações:

**Inconsistência 4:**

- Coluna: cidade
- Problema: Cidade cadastradas com letras minuscula/maisculas
- Quantidade de registros: 60
- Observações:

**Inconsistência 4:**

- Coluna: data_nascimento
- Problema: Alguns valores ausentes
- Quantidade de registros: 3
- Observações:

**Inconsistência 6:**

- Coluna: id_convenio
- Problema: Pacientes sem convênio informado
- Quantidade de registros: 4
- Observações:

## 3. Possíveis tratamentos

- Padronizar as colunas nome_paciente, sexo e cidade para todos os dados ficarem no mesmo formato (maisculo ou minusculo)
- Padronizar a coluna CPF para os dados ficarem no mesmo formato (sem caracteres especiais ou com caracteres especiais)
- Verificar os valores ausentes para a análise