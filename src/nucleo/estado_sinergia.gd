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
