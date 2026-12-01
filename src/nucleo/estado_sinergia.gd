class_name EstadoSinergia
extends RefCounted

var dados: DadosSinergia
var contagem_atual: int = 0
var proximo_patamar: int = 0
var patamar_ativo: PatamarSinergia = null


func esta_ativa() -> bool:
	return patamar_ativo != null


func texto_progresso() -> String:
	if proximo_patamar > 0:
		return "%d/%d" % [contagem_atual, proximo_patamar]
	return str(contagem_atual)


func texto_efeito() -> String:
	if patamar_ativo != null:
		return patamar_ativo.resumo_efeito
	return ""


func formatar_tooltip() -> String:
	if dados == null:
		return ""

	var secoes: PackedStringArray = PackedStringArray()
	var status := "Ativa" if esta_ativa() else "Em progresso (%s)" % texto_progresso()
	secoes.append("%s — %s" % [dados.nome, status])

	if not dados.descricao.is_empty():
		secoes.append(dados.descricao)

	secoes.append("Alcance: %s" % _texto_alcance())

	if dados.patamares.size() > 0:
		var linhas_patamares := PackedStringArray()
		linhas_patamares.append("Patamares:")
		for patamar: PatamarSinergia in dados.patamares:
			if patamar == null:
				continue
			var prefixo := "▶ " if patamar == patamar_ativo else "• "
			var requisito := _texto_requisito(patamar)
			linhas_patamares.append("%s%s: %s" % [prefixo, requisito, patamar.resumo_efeito])
		secoes.append("\n".join(linhas_patamares))

	return "\n\n".join(secoes)


func _texto_alcance() -> String:
	match dados.alcance:
		DadosSinergia.Alcance.TABULEIRO:
			return "Todo o tabuleiro"
		DadosSinergia.Alcance.PROPRIA_ESPECIE:
			return "Própria espécie"
		DadosSinergia.Alcance.ESPECIE_ALVO:
			return "Apenas %s" % _nome_especie(dados.especie_alvo)
	return "Todo o tabuleiro"


func _texto_requisito(patamar: PatamarSinergia) -> String:
	if dados.tipo == DadosSinergia.Tipo.VERTICAL_ESPECIE:
		return "%d árvores" % patamar.quantidade_minima
	return "Combinação completa"


func _nome_especie(id_especie: StringName) -> String:
	match id_especie:
		&"aroeira":
			return "Aroeira"
		&"umburana":
			return "Umburana"
		&"barauna":
			return "Baraúna"
	return String(id_especie).capitalize()
