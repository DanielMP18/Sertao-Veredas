class_name Celula
extends Button

signal clicada(indice: int)

const CHAO_VAZIO := preload("res://assets/arte/tabuleiro/chao_vazio.png")
const CHAO_DESTACADO := preload("res://assets/arte/tabuleiro/chao_destacado.png")
const ICONE_VIDA := preload("res://assets/arte/icones/vida.png")

var indice: int = -1
var _arvore: ArvorePlantada

@onready var _imagem_arvore: TextureRect = $ImagemArvore
@onready var _barra_vida: HBoxContainer = $BarraVida
@onready var _rotulo_vida: Label = $BarraVida/RotuloVida


func _ready() -> void:
	var estilo_vazio := _criar_estilo(CHAO_VAZIO)
	var estilo_destacado := _criar_estilo(CHAO_DESTACADO)
	add_theme_stylebox_override(&"normal", estilo_vazio)
	add_theme_stylebox_override(&"disabled", estilo_vazio)
	add_theme_stylebox_override(&"hover", estilo_destacado)
	add_theme_stylebox_override(&"pressed", estilo_destacado)
	add_theme_stylebox_override(&"hover_pressed", estilo_destacado)
	add_theme_stylebox_override(&"focus", StyleBoxEmpty.new())
	($BarraVida/IconeVida as TextureRect).texture = ICONE_VIDA
	pressed.connect(_ao_pressionar)
	_atualizar_visual()


func configurar(indice_celula: int) -> void:
	indice = indice_celula


func definir_arvore(arvore: ArvorePlantada) -> void:
	remover_arvore()
	_arvore = arvore
	_arvore.vida_alterada.connect(_ao_alterar_vida)
	_atualizar_visual()


func remover_arvore() -> void:
	if _arvore != null and _arvore.vida_alterada.is_connected(_ao_alterar_vida):
		_arvore.vida_alterada.disconnect(_ao_alterar_vida)
	_arvore = null
	_atualizar_visual()


func obter_arvore() -> ArvorePlantada:
	return _arvore


func esta_vazia() -> bool:
	return _arvore == null


func _ao_pressionar() -> void:
	clicada.emit(indice)


func _ao_alterar_vida(_atual: float, _maxima: float) -> void:
	_atualizar_visual()


func _criar_estilo(textura_chao: Texture2D) -> StyleBoxTexture:
	var estilo := StyleBoxTexture.new()
	estilo.texture = textura_chao
	return estilo


func _atualizar_visual() -> void:
	if _imagem_arvore == null:
		return

	if _arvore == null:
		_imagem_arvore.texture = null
		_barra_vida.visible = false
		tooltip_text = "Espaço vazio — selecione uma semente na loja e clique para plantar."
		return

	_imagem_arvore.texture = _arvore.dados.textura_para_vida(_arvore.vida)
	_barra_vida.visible = true
	_rotulo_vida.text = "%s/%s" % [
		_formatar_numero(_arvore.vida),
		_formatar_numero(_arvore.dados.vida_maxima),
	]
	tooltip_text = _arvore.dados.formatar_tooltip_tabuleiro(_arvore.vida)


func _formatar_numero(valor: float) -> String:
	if is_equal_approx(valor, roundf(valor)):
		return str(int(roundf(valor)))
	return "%.1f" % valor
