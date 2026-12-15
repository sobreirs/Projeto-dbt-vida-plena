-- 5. Qual o saldo devedor total e em quantos atendimentos há saldo a receber?
SELECT
	SUM(saldo_devedor) FILTER (
		WHERE saldo_devedor > 0
	) AS "Saldo Devedor Total",
	count(*) FILTER (
		WHERE saldo_devedor > 0
	) AS "Qtd de Atendimentos com Saldo Devedor"
FROM
	{{ ref('fct_agendamentos') }}