class_name SistemaSinergias
extends RefCounted

var _catalogo: CatalogoSinergias


func _init(catalogo: CatalogoSinergias = null) -> void:
	_catalogo = catalogo


func avaliar(arvores: Array[ArvorePlantada]) -> ResumoSinergias:
	var resumo := ResumoSinergias.new()
	if _catalogo == null:
		return resumo

	resumo.multiplicador_dano_minimo = _catalogo.multiplicador_dano_minimo
	var contagem_por_especie := _contar_especies(arvores)

	for sinergia: DadosSinergia in _catalogo.sinergias:
		if sinergia == null:
			continue
		var estado := _avaliar_sinergia(sinergia, contagem_por_especie)
		resumo.estados.append(estado)
		if estado.esta_ativa():
			resumo.ativas.append(estado)
			_aplicar_patamar(resumo, sinergia, estado.patamar_ativo)

	return resumo


func _contar_especies(arvores: Array[ArvorePlantada]) -> Dictionary:
	var contagem: Dictionary = {}
	for arvore: ArvorePlantada in arvores:
		if arvore == null or arvore.esta_morta() or arvore.dados == null:
			continue
		var id_especie: StringName = arvore.dados.id
		contagem[id_especie] = int(contagem.get(id_especie, 0)) + 1
	return contagem


func _avaliar_sinergia(sinergia: DadosSinergia, contagem_por_especie: Dictionary) -> EstadoSinergia:
	var estado := EstadoSinergia.new()
	estado.dados = sinergia

	if sinergia.tipo == DadosSinergia.Tipo.VERTICAL_ESPECIE:
		if sinergia.especies_requeridas.size() > 0:
			var id_especie: StringName = sinergia.especies_requeridas[0]
			estado.contagem_atual = int(contagem_por_especie.get(id_especie, 0))
		_resolver_patamar_vertical(estado, sinergia.patamares)
		return estado

	var presentes: int = 0
	for id_especie: StringName in sinergia.especies_requeridas:
		if int(contagem_por_especie.get(id_especie, 0)) >= 1:
			presentes += 1
	estado.contagem_atual = presentes
	estado.proximo_patamar = sinergia.especies_requeridas.size()

	if presentes == sinergia.especies_requeridas.size() and presentes > 0:
		for patamar: PatamarSinergia in sinergia.patamares:
			if patamar != null and presentes >= patamar.quantidade_minima:
				if estado.patamar_ativo == null or patamar.quantidade_minima > estado.patamar_ativo.quantidade_minima:
					estado.patamar_ativo = patamar

	return estado


func _resolver_patamar_vertical(estado: EstadoSinergia, patamares: Array[PatamarSinergia]) -> void:
	var maior_minimo: int = 0
	var proximo_acima: int = 0

	for patamar: PatamarSinergia in patamares:
		if patamar == null:
			continue
		if patamar.quantidade_minima > maior_minimo:
			maior_minimo = patamar.quantidade_minima
		if estado.contagem_atual >= patamar.quantidade_minima:
			if estado.patamar_ativo == null or patamar.quantidade_minima > estado.patamar_ativo.quantidade_minima:
				estado.patamar_ativo = patamar
		elif proximo_acima == 0 or patamar.quantidade_minima < proximo_acima:
			proximo_acima = patamar.quantidade_minima

	if proximo_acima > 0:
		estado.proximo_patamar = proximo_acima
	else:
		estado.proximo_patamar = maior_minimo


func _aplicar_patamar(resumo: ResumoSinergias, sinergia: DadosSinergia, patamar: PatamarSinergia) -> void:
	resumo.bonus_creditos += patamar.bonus_creditos
	var fator_purificacao: float = 1.0 + patamar.bonus_purificacao_percentual
	var fator_dano: float = maxf(0.0, 1.0 - patamar.reducao_dano_percentual)

	match sinergia.alcance:
		DadosSinergia.Alcance.TABULEIRO:
			resumo.multiplicador_purificacao_global *= fator_purificacao
			resumo.multiplicador_dano_global *= fator_dano
		DadosSinergia.Alcance.PROPRIA_ESPECIE:
			if sinergia.especies_requeridas.size() > 0:
				_multiplicar_especie(resumo, sinergia.especies_requeridas[0], fator_purificacao, fator_dano)
		DadosSinergia.Alcance.ESPECIE_ALVO:
			if sinergia.especie_alvo != &"":
				_multiplicar_especie(resumo, sinergia.especie_alvo, fator_purificacao, fator_dano)


func _multiplicar_especie(
	resumo: ResumoSinergias,
	id_especie: StringName,
	fator_purificacao: float,
	fator_dano: float
) -> void:
	var pur_atual: float = float(resumo.multiplicador_purificacao_por_especie.get(id_especie, 1.0))
	resumo.multiplicador_purificacao_por_especie[id_especie] = pur_atual * fator_purificacao
	var dano_atual: float = float(resumo.multiplicador_dano_por_especie.get(id_especie, 1.0))
	resumo.multiplicador_dano_por_especie[id_especie] = dano_atual * fator_dano
