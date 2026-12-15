-- 6. Qual convênio gerou mais receita?
SELECT
	conv.nome_convenio,
	SUM(agd.valor_cobrado) AS "Valor Total por Convênio"
FROM
	{{ ref('fct_agendamentos') }} AS agd
INNER JOIN {{ ref("stg_convenios") }} AS conv
	ON conv.id_convenio = agd.id_convenio
GROUP BY 
	agd.id_convenio,
	conv.nome_convenio
ORDER BY "Valor Total por Convênio" DESC
LIMIT 1