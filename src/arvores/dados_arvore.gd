class_name DadosArvore
extends Resource

@export var id: StringName = &""
@export var nome: String = ""
@export_multiline var descricao: String = ""
@export var custo: int = 10
@export var vida_maxima: float = 30.0
@export var purificacao: float = 5.0
@export var cor: Color = Color.FOREST_GREEN
@export var textura: Texture2D
@export var textura_saudavel: Texture2D
@export var textura_ferida: Texture2D
@export var textura_morrendo: Texture2D


func textura_para_vida(vida: float) -> Texture2D:
	var fracao := vida / vida_maxima
	var escolhida: Texture2D = textura_morrendo
	if fracao > 0.66:
		escolhida = textura_saudavel
	elif fracao > 0.33:
		escolhida = textura_ferida
	if escolhida == null:
		return textura
	return escolhida
