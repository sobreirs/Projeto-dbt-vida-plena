# Projeto dbt — Clínica Vida Plena

Base analítica única (dbt Core + PostgreSQL) para a **Clínica Vida Plena** (Anápolis-GO). O projeto padroniza os dados de agendamento e financeiro e entrega métricas de receita, faltas e inadimplência, com regras de negócio documentadas e testadas.

---

## 1. Pré-requisitos

| Ferramenta | Versão usada |
|---|---|
| PostgreSQL (com `psql`) | 14+ |
| Python | 3.14 (`.python-version`) |
| [uv](https://docs.astral.sh/uv/) | recente |
| dbt-core / dbt-postgres | 1.12.8 / 1.11.0 (instalados pelo `uv sync`) |
| Git | necessário para o `dbt deps` |

---

## 2. Como rodar do zero

### Passo 1 — Clonar o repositório e instalar as dependências

```bash
git clone <URL-DO-REPOSITORIO>
cd Projeto-dbt-Vida-Plena
uv sync
```

### Passo 2 — Criar o banco de origem (executar o script SQL)

O dbt não cria os dados de origem. Eles vêm do script `database/01_criar_banco_clinica.sql`, que cria e popula o schema `clinica_origem` (`pacientes`, `medicos`, `agendamentos` e `pagamentos`).

O script cria apenas o **schema**, não o banco. Crie o banco `vida_plena` e execute o script dentro dele:

```bash
psql -U postgres -h localhost -c "CREATE DATABASE vida_plena;"
psql -U postgres -h localhost -d vida_plena -f database/01_criar_banco_clinica.sql
```

> O script começa com `DROP SCHEMA IF EXISTS clinica_origem CASCADE`, então pode ser executado de novo para recriar os dados originais.

### Passo 3 — Configurar a conexão do dbt (`profiles.yml`)

O `profiles.yml` não faz parte do repositório (contém credenciais). Crie o arquivo em `C:\Users\<usuario>\.dbt\profiles.yml` (Windows) ou `~/.dbt/profiles.yml` (Linux/macOS):

```yaml
analytics:            # mesmo nome do "profile" no dbt_project.yml
  target: dev
  outputs:
    dev:
      type: postgres
      host: localhost
      port: 5432
      user: postgres
      password: sua_senha
      dbname: vida_plena
      schema: public
      threads: 4
```

### Passo 4 — Rodar o dbt

Todos os comandos são executados **dentro da pasta `analytics/`**:

```bash
cd analytics

uv run dbt deps      # instala o dbt_utils
uv run dbt debug     # valida a conexão
uv run dbt seed      # carrega os 3 CSVs no schema raw
uv run dbt build     # roda modelos + testes na ordem do DAG
```

### Passo 5 — Documentação e linhagem

```bash
uv run dbt docs generate
uv run dbt docs serve    # http://localhost:8080
```

Grafo de linhagem (`docs/linhagem.png`):

![Grafo de linhagem do projeto](docs/linhagem.png)

### Passo 6 — Respostas às perguntas da diretoria

As 8 análises estão em `analytics/analyses/` (um `.sql` por pergunta) e os resultados em `analytics/analyses/respostas.md`. Para executar uma análise:

```bash
uv run dbt show --select p1_total_receita_atendimentos_ticket_medio
```

---

## 3. Estrutura do projeto

```
Projeto-dbt-Vida-Plena/
├── database/
│   └── 01_criar_banco_clinica.sql      # cria o schema clinica_origem
├── docs/
│   ├── data_discovery/                 # exploração dos dados de origem
│   └── linhagem.png                    # grafo de linhagem
├── pyproject.toml / uv.lock            # dependências Python
└── analytics/                          # projeto dbt
    ├── dbt_project.yml                 # materializações, schemas e var data_referencia
    ├── packages.yml                    # dbt_utils
    ├── seeds/                          # raw_especialidades, raw_convenios, raw_procedimentos
    ├── macros/
    │   ├── somente_numeros.sql         # limpa o CPF (só dígitos)
    │   └── generate_schema_name.sql    # usa o nome exato do schema (staging, marts, ...)
    ├── models/
    │   ├── staging/                    # _sources.yml, stg_*.sql, schema.yml
    │   ├── intermediate/               # int_agendamentos_enriquecidos
    │   └── marts/                      # fct_agendamentos, dim_pacientes, dim_medico
    ├── tests/                          # 2 testes singulares
    └── analyses/                       # SQL das perguntas + respostas.md
```

### Camadas e schemas

| Camada | Schema | Materialização | Conteúdo |
|---|---|---|---|
| Origem | `clinica_origem` | script SQL | 4 tabelas lidas com `source()` |
| Seeds | `raw` | tabela | 3 CSVs lidos com `ref()` |
| Staging | `staging` | view | 1 modelo por tabela, dados limpos |
| Intermediate | `intermediate` | view | `int_agendamentos_enriquecidos` |
| Marts | `marts` | tabela | `fct_agendamentos`, `dim_pacientes`, `dim_medico` |

Fluxo: `sources + seeds → stg_* → int_agendamentos_enriquecidos → marts`.

---

## 4. Regras de negócio aplicadas

- **Atendimento realizado** = agendamento com status `realizada`. Só ele gera receita.
- **Agendamentos futuros** (`agendada`, 16 linhas em julho/2026) ficam fora das métricas.
- **valor_cobrado** = `valor_tabela × percentual_tabela / 100`, pelo convênio do paciente. Vale **0** para agendamentos não realizados.
- **Paciente sem convênio** (4 pacientes) é tratado como **Particular**.
- **Receita recebida** = soma dos pagamentos de atendimentos realizados.
- **saldo_devedor** = `valor_cobrado − valor_pago`.
- **Ticket médio** = receita recebida ÷ atendimentos realizados.
- **Taxa de falta** = `faltas ÷ (realizados + faltas)`, em %. Cancelados e agendados ficam fora.
- **Idade** calculada na data de referência `2026-06-30`, definida na variável `data_referencia` do `dbt_project.yml`. Para alterar: `uv run dbt build --vars '{data_referencia: "2026-12-31"}'`.
- **Faixas etárias:** `menor_18`, `18_39`, `40_59`, `60_mais` e `nao_informada` (sem data de nascimento).

---

## 5. Decisões de limpeza e armadilhas tratadas

| Problema encontrado | Tratamento |
|---|---|
| Nomes e cidades em caixa mista | `INITCAP()` no staging |
| CPF com e sem pontuação | Macro `somente_numeros(coluna)` → sempre 11 dígitos (testado) |
| `sexo` em minúsculo | `UPPER()` |
| `status` com caixa mista e espaços (`' Realizada '`, `FALTOU`) | `LOWER(TRIM())` |
| Paciente sem convênio | `COALESCE(id_convenio, 1)` → Particular |
| Data de nascimento ausente | Mantida nula; faixa etária `nao_informada` |
| **Pagamentos parcelados** | Pagamentos somados **antes** do join, mantendo 1 linha por agendamento |
| **Pagamentos ligados a faltas** (3 pagamentos, R$ 178,50) | Mantidos no `stg_pagamentos`, mas fora da receita (`valor_pago = 0` quando o status não é `realizada`) |
| Médico inativo com atendimentos realizados | Mantido em `dim_medico`; a receita dele continua contando |
| Pacientes e médicos sem atendimento | `COALESCE(..., 0)`: aparecem com 0, nunca nulo |

---

## 6. Testes

- **Genéricos:** `unique`, `not_null`, `relationships` entre as tabelas, `accepted_values` (`status`, `sexo`, `faixa_etaria`) e `dbt_utils.expression_is_true` (`LENGTH(cpf) = 11`, `valor_cobrado >= 0`, `valor_pago >= 0`).
- **Singulares (`analytics/tests/`):**
  - `assert_saldo_devedor_nao_negativo.sql`: nenhum atendimento com saldo devedor negativo.
  - `assert_atendimento_apos_data_referencia.sql`: nenhum atendimento realizado depois da data de referência.
