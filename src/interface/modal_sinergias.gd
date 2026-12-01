class_name ModalSinergias
extends Control

@onready var _fundo: ColorRect = $Fundo
@onready var _botao_fechar: Button = %BotaoFechar
@onready var _subtitulo: Label = %Subtitulo
@onready var _lista_detalhes: VBoxContainer = %ListaDetalhes


func _ready() -> void:
	visible = false
	_botao_fechar.pressed.connect(fechar)
	_fundo.gui_input.connect(_ao_clicar_fundo)


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed(&"ui_cancel"):
		fechar()
		get_viewport().set_input_as_handled()


func configurar(catalogo_sinergias: CatalogoSinergias, catalogo_arvores: CatalogoArvores = null) -> void:
	if _lista_detalhes == null:
		return

	for filho: Node in _lista_detalhes.get_children():
		_lista_detalhes.remove_child(filho)
		filho.queue_free()

	if catalogo_sinergias == null:
		_subtitulo.text = "Nenhuma sinergia configurada."
		return

	var reducao_maxima: int = int(roundf((1.0 - catalogo_sinergias.multiplicador_dano_minimo) * 100.0))
	_subtitulo.text = (
		"Plante múltiplas árvores da mesma espécie ou combine espécies diferentes para "
		+ "ativar bônus acumuláveis durante as rodadas (redução de dano limitada a %d%%)."
	) % reducao_maxima

	for sinergia: DadosSinergia in catalogo_sinergias.sinergias:
		if sinergia == null:
			continue
		_lista_detalhes.add_child(_criar_cartao_sinergia(sinergia, catalogo_arvores))


func abrir() -> void:
	visible = true


func fechar() -> void:
	visible = false


func _ao_clicar_fundo(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var clique := event as InputEventMouseButton
		if clique.pressed and clique.button_index == MOUSE_BUTTON_LEFT:
			fechar()


func _criar_cartao_sinergia(sinergia: DadosSinergia, catalogo_arvores: CatalogoArvores) -> PanelContainer:
	var cartao := PanelContainer.new()
	cartao.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var estilo := StyleBoxFlat.new()
	estilo.bg_color = Color(0.9607843, 0.92156863, 0.81960785, 1)
	estilo.border_width_left = 2
	estilo.border_width_top = 2
	estilo.border_width_right = 2
	estilo.border_width_bottom = 2
	estilo.border_color = Color(0.56078434, 0.39215687, 0.21176471, 1)
	estilo.corner_radius_top_left = 6
	estilo.corner_radius_top_right = 6
	estilo.corner_radius_bottom_right = 6
	estilo.corner_radius_bottom_left = 6
	estilo.content_margin_left = 14.0
	estilo.content_margin_top = 12.0
	estilo.content_margin_right = 14.0
	estilo.content_margin_bottom = 12.0
	cartao.add_theme_stylebox_override(&"panel", estilo)

	var coluna := VBoxContainer.new()
	coluna.add_theme_constant_override(&"separation", 4)
	cartao.add_child(coluna)

	var cabecalho := HBoxContainer.new()
	cabecalho.add_theme_constant_override(&"separation", 8)
	coluna.add_child(cabecalho)

	var rotulo_nome := Label.new()
	rotulo_nome.text = sinergia.nome
	rotulo_nome.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rotulo_nome.add_theme_font_size_override(&"font_size", 18)
	rotulo_nome.add_theme_color_override(&"font_color", Color(0.16, 0.36, 0.12))
	cabecalho.add_child(rotulo_nome)

	var rotulo_tipo := Label.new()
	rotulo_tipo.text = "%s • %s" % [_texto_tipo(sinergia), _texto_alcance(sinergia, catalogo_arvores)]
	rotulo_tipo.add_theme_font_size_override(&"font_size", 14)
	rotulo_tipo.add_theme_color_override(&"font_color", Color(0.42, 0.32, 0.20))
	cabecalho.add_child(rotulo_tipo)

	if not sinergia.descricao.is_empty():
		var rotulo_desc := Label.new()
		rotulo_desc.text = sinergia.descricao
		rotulo_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rotulo_desc.add_theme_font_size_override(&"font_size", 15)
		coluna.add_child(rotulo_desc)

	var especies := _nomes_especies(sinergia.especies_requeridas, catalogo_arvores)
	if not especies.is_empty():
		var rotulo_especies := Label.new()
		rotulo_especies.text = "Espécies: %s" % especies
		rotulo_especies.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rotulo_especies.add_theme_font_size_override(&"font_size", 14)
		rotulo_especies.add_theme_color_override(&"font_color", Color(0.32, 0.24, 0.15))
		coluna.add_child(rotulo_especies)

	for patamar: PatamarSinergia in sinergia.patamares:
		if patamar == null:
			continue
		var rotulo_patamar := Label.new()
		var prefixo := "%d árvores" % patamar.quantidade_minima if sinergia.tipo == DadosSinergia.Tipo.VERTICAL_ESPECIE else "Combinação completa"
		rotulo_patamar.text = "• %s: %s" % [prefixo, patamar.resumo_efeito]
		rotulo_patamar.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rotulo_patamar.add_theme_font_size_override(&"font_size", 15)
		coluna.add_child(rotulo_patamar)

	return cartao


func _texto_tipo(sinergia: DadosSinergia) -> String:
	if sinergia.tipo == DadosSinergia.Tipo.VERTICAL_ESPECIE:
		return "Por quantidade"
	return "Combinação de espécies"


func _texto_alcance(sinergia: DadosSinergia, catalogo_arvores: CatalogoArvores) -> String:
	match sinergia.alcance:
		DadosSinergia.Alcance.TABULEIRO:
			return "Alcance: Todo o tabuleiro"
		DadosSinergia.Alcance.PROPRIA_ESPECIE:
			return "Alcance: Própria espécie"
		DadosSinergia.Alcance.ESPECIE_ALVO:
			return "Alcance: Apenas %s" % _resolver_nome_especie(sinergia.especie_alvo, catalogo_arvores)
	return "Alcance: Todo o tabuleiro"


func _nomes_especies(ids: Array[StringName], catalogo_arvores: CatalogoArvores) -> String:
	var nomes := PackedStringArray()
	for id_especie: StringName in ids:
		nomes.append(_resolver_nome_especie(id_especie, catalogo_arvores))
	return ", ".join(nomes)


func _resolver_nome_especie(id_especie: StringName, catalogo_arvores: CatalogoArvores) -> String:
	if catalogo_arvores != null:
		var dados := catalogo_arvores.obter_por_id(id_especie)
		if dados != null and not dados.nome.is_empty():
			return dados.nome
	return String(id_especie).capitalize()
