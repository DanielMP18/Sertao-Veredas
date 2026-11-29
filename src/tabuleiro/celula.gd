class_name Celula
extends Button

signal clicada(indice: int)

const COR_VAZIA := Color(0.42, 0.33, 0.22)

var indice: int = -1
var _arvore: ArvorePlantada
var _estilo: StyleBoxFlat


func _ready() -> void:
	_estilo = StyleBoxFlat.new()
	_estilo.set_corner_radius_all(6)
	_estilo.set_content_margin_all(8.0)
	for nome_estilo: StringName in [&"normal", &"hover", &"pressed", &"focus"]:
		add_theme_stylebox_override(nome_estilo, _estilo)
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


func _atualizar_visual() -> void:
	if _estilo == null:
		return

	if _arvore == null:
		text = "Vazio"
		_estilo.bg_color = COR_VAZIA
		return

	text = "%s\n%s/%s" % [
		_arvore.dados.nome,
		_formatar_numero(_arvore.vida),
		_formatar_numero(_arvore.dados.vida_maxima),
	]
	_estilo.bg_color = _arvore.dados.cor


func _formatar_numero(valor: float) -> String:
	if is_equal_approx(valor, roundf(valor)):
		return str(int(roundf(valor)))
	return "%.1f" % valor
