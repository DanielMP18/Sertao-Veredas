class_name ResumoSinergias
extends RefCounted

var estados: Array[EstadoSinergia] = []
var ativas: Array[EstadoSinergia] = []
var multiplicador_purificacao_global: float = 1.0
var multiplicador_purificacao_por_especie: Dictionary = {}
var multiplicador_dano_global: float = 1.0
var multiplicador_dano_por_especie: Dictionary = {}
var multiplicador_dano_minimo: float = 0.35
var bonus_creditos: int = 0


func obter_multiplicador_purificacao(id_especie: StringName) -> float:
	return multiplicador_purificacao_global * float(
		multiplicador_purificacao_por_especie.get(id_especie, 1.0)
	)


func obter_multiplicador_dano(id_especie: StringName) -> float:
	var bruto: float = multiplicador_dano_global * float(
		multiplicador_dano_por_especie.get(id_especie, 1.0)
	)
	return maxf(multiplicador_dano_minimo, bruto)


func nomes_ativas() -> PackedStringArray:
	var nomes := PackedStringArray()
	for estado: EstadoSinergia in ativas:
		if estado.dados == null:
			continue
		if estado.dados.tipo == DadosSinergia.Tipo.VERTICAL_ESPECIE and estado.patamar_ativo != null:
			nomes.append("%s (%d)" % [estado.dados.nome, estado.patamar_ativo.quantidade_minima])
		else:
			nomes.append(estado.dados.nome)
	return nomes
