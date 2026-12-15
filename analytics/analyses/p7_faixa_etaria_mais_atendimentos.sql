-- 7. Qual faixa etária concentrou mais atendimentos realizados?
SELECT
	pac.faixa_etaria,
	COUNT(agd.*) FILTER (
		WHERE agd.status_agendamento = 'realizada'
	) AS qtd_atendimentos
FROM
	{{ ref('fct_agendamentos') }} AS agd
INNER JOIN {{ ref('dim_pacientes') }} AS pac
	ON pac.id_paciente = agd.id_paciente
GROUP BY 
	pac.faixa_etaria
ORDER BY qtd_atendimentos DESC
LIMIT 1;