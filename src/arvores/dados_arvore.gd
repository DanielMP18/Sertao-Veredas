class_name DadosArvore
extends Resource

@export var id: StringName = &""
@export var nome: String = ""
@export var nome_cientifico: String = ""
@export_multiline var descricao: String = ""
@export_multiline var descricao_real: String = ""
@export_multiline var curiosidades: String = ""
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


func formatar_tooltip_loja() -> String:
	var secoes: PackedStringArray = PackedStringArray()
	secoes.append(_titulo_completo())

	var gameplay := "No jogo:\nCusto: %d | Vida: %s | Purificação: %s/rodada" % [
		custo,
		_formatar_numero(vida_maxima),
		_formatar_numero(purificacao),
	]
	if not descricao.is_empty():
		gameplay += "\n" + descricao
	secoes.append(gameplay)

	if not descricao_real.is_empty():
		secoes.append("Na natureza:\n" + descricao_real)
	if not curiosidades.is_empty():
		secoes.append("Curiosidades / Wiki:\n" + curiosidades)

	return "\n\n".join(secoes)


func formatar_tooltip_tabuleiro(vida_atual: float) -> String:
	var secoes: PackedStringArray = PackedStringArray()
	secoes.append(_titulo_completo())
	secoes.append("Vida: %s/%s | Purificação base: %s/rodada" % [
		_formatar_numero(vida_atual),
		_formatar_numero(vida_maxima),
		_formatar_numero(purificacao),
	])
	if not descricao_real.is_empty():
		secoes.append("Na natureza:\n" + descricao_real)
	return "\n\n".join(secoes)


func _titulo_completo() -> String:
	if not nome_cientifico.is_empty():
		return "%s (%s)" % [nome, nome_cientifico]
	return nome


func _formatar_numero(valor: float) -> String:
	if is_equal_approx(valor, roundf(valor)):
		return str(int(roundf(valor)))
	return "%.1f" % valor
