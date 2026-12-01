class_name SistemaPoluicao
extends RefCounted

var _config: ConfigJogo


func _init(config: ConfigJogo) -> void:
	_config = config


func resolver_rodada(
	poluicao_atual: float,
	numero_rodada: int,
	arvores: Array[ArvorePlantada],
	resumo_sinergias: ResumoSinergias = null
) -> ResultadoRodada:
	var resultado := ResultadoRodada.new()
	resultado.numero_rodada = numero_rodada
	resultado.poluicao_antes = poluicao_atual
	resultado.poluicao_gerada = (
		_config.poluicao_base_por_rodada
		+ _config.crescimento_poluicao_por_rodada * (numero_rodada - 1)
	)

	var poluicao_disponivel := poluicao_atual + resultado.poluicao_gerada
	var purificacao_total: float = 0.0
	for arvore in arvores:
		if arvore != null and not arvore.esta_morta():
			var multiplicador: float = 1.0
			if resumo_sinergias != null and arvore.dados != null:
				multiplicador = resumo_sinergias.obter_multiplicador_purificacao(arvore.dados.id)
			purificacao_total += arvore.dados.purificacao * multiplicador

	resultado.poluicao_removida = minf(purificacao_total, poluicao_disponivel)
	resultado.poluicao_depois = poluicao_disponivel - resultado.poluicao_removida
	if resultado.poluicao_depois > _config.limite_vitoria_poluicao:
		resultado.dano_por_arvore = resultado.poluicao_depois * _config.dano_por_poluicao
	if resumo_sinergias != null:
		resultado.creditos_sinergias = resumo_sinergias.bonus_creditos
		resultado.sinergias_ativas = resumo_sinergias.nomes_ativas()
	resultado.creditos_ganhos = (
		_config.creditos_por_rodada
		+ int(resultado.poluicao_removida * _config.creditos_por_poluicao_removida)
		+ resultado.creditos_sinergias
	)
	return resultado
