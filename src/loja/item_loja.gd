class_name ItemLoja
extends Button

signal escolhido(dados: DadosArvore)

var _dados: DadosArvore
var _destacado: bool = false


func _ready() -> void:
	toggle_mode = true
	set_pressed_no_signal(_destacado)
	pressed.connect(_ao_pressionar)
	_atualizar_visual()


func configurar(dados: DadosArvore) -> void:
	_dados = dados
	_atualizar_visual()


func obter_dados() -> DadosArvore:
	return _dados


func definir_disponivel(valor: bool) -> void:
	disabled = not valor


func definir_destaque(valor: bool) -> void:
	_destacado = valor
	set_pressed_no_signal(valor)


func _ao_pressionar() -> void:
	set_pressed_no_signal(_destacado)
	if _dados != null:
		escolhido.emit(_dados)


func _atualizar_visual() -> void:
	if _dados == null:
		text = ""
		tooltip_text = ""
		icon = null
		return

	icon = _miniatura(_dados.textura_para_vida(_dados.vida_maxima))

	text = "%s\nCusto: %d | Vida: %s | Purificação: %s" % [
		_dados.nome,
		_dados.custo,
		_formatar_numero(_dados.vida_maxima),
		_formatar_numero(_dados.purificacao),
	]
	tooltip_text = _dados.formatar_tooltip_loja()


# Amplia a arte da árvore 2x sem borrar os pixels.
func _miniatura(textura_arvore: Texture2D) -> Texture2D:
	if textura_arvore == null:
		return null
	var imagem := textura_arvore.get_image()
	imagem.resize(imagem.get_width() * 2, imagem.get_height() * 2, Image.INTERPOLATE_NEAREST)
	return ImageTexture.create_from_image(imagem)


func _formatar_numero(valor: float) -> String:
	if is_equal_approx(valor, roundf(valor)):
		return str(int(roundf(valor)))
	return "%.1f" % valor
