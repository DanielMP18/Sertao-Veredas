extends Control

const CENA_PRINCIPAL: PackedScene = preload("res://src/principal/principal.tscn")
const INTERVALO_CARACTERE: float = 0.032
const PAUSA_PARAGRAFO: float = 0.35
const PAUSA_FINAL: float = 0.9
const TEXTO_ABERTURA := """A Caatinga só existe no Brasil. Resistiu à seca por milênios.

Mas não resiste à constante destruição causada por nós.

Em 1985, a vegetação nativa cobria 74% do bioma. Hoje, restam 63%. Em 40 anos, perdemos quase 10 milhões de hectares, quase um Pernambuco inteiro. Quase tudo virou pasto e lavoura.

Só em 2025, derrubamos 880 mil hectares. Mais de 2 mil por dia.

Sem vegetação, o solo seca, e o sertão vira deserto. No Brasil, a área atingida pela desertificação cresceu 170 mil km² em 20 anos. 39 milhões de pessoas vivem em áreas ameaçadas.

Mas a Caatinga sabe se recuperar. Onde paramos de destruir, 4,4 milhões de hectares já voltaram a ser vegetação nativa.

[b]Ela se salvaria sozinha, se a gente deixasse. Agora, cada semente é a chance de consertar o que fizemos.[/b]"""
const FONTES_ABERTURA := "Fontes: MapBiomas (Coleção 11, 2026) e INSA/Sudene."

@onready var _texto: RichTextLabel = %TextoAbertura
@onready var _fontes: Label = %Fontes
@onready var _instrucao: Label = %Instrucao
@onready var _botao_iniciar: Button = %BotaoIniciar
@onready var _temporizador: Timer = %Temporizador

var _texto_sem_formatacao: String
var _digitacao_finalizada: bool = false
var _mudanca_em_andamento: bool = false


func _ready() -> void:
	_texto.bbcode_enabled = true
	_texto.text = TEXTO_ABERTURA
	_texto.visible_characters = 0
	_texto_sem_formatacao = _texto.get_parsed_text()
	_fontes.text = FONTES_ABERTURA
	_fontes.hide()
	_botao_iniciar.hide()
	_botao_iniciar.pressed.connect(_iniciar_partida)
	_instrucao.text = "Pressione qualquer tecla ou clique para completar o texto."
	_temporizador.one_shot = true
	_temporizador.timeout.connect(_ao_temporizador)
	_temporizador.start(INTERVALO_CARACTERE)


func _input(evento: InputEvent) -> void:
	if not _eh_entrada_de_avanco(evento):
		return

	get_viewport().set_input_as_handled()
	if not _digitacao_finalizada:
		_concluir_digitacao()
		return

	_iniciar_partida()


func _ao_temporizador() -> void:
	if _digitacao_finalizada:
		_instrucao.text = "Pressione qualquer tecla ou clique para iniciar."
		_instrucao.show()
		_botao_iniciar.show()
		_botao_iniciar.grab_focus()
		return

	var total_caracteres: int = _texto.get_total_character_count()
	if _texto.visible_characters >= total_caracteres:
		_concluir_digitacao()
		return

	_texto.visible_characters += 1
	if _texto.visible_characters >= total_caracteres:
		_concluir_digitacao()
		return

	var intervalo := INTERVALO_CARACTERE
	if (
		_texto.visible_characters >= 2
		and _texto_sem_formatacao.substr(_texto.visible_characters - 2, 2) == "\n\n"
	):
		intervalo = PAUSA_PARAGRAFO
	_temporizador.start(intervalo)


func _concluir_digitacao() -> void:
	if _digitacao_finalizada:
		return

	_digitacao_finalizada = true
	_temporizador.stop()
	_texto.visible_characters = _texto.get_total_character_count()
	_fontes.show()
	_instrucao.hide()
	_temporizador.start(PAUSA_FINAL)


func _iniciar_partida() -> void:
	if _mudanca_em_andamento:
		return

	_mudanca_em_andamento = true
	var erro := get_tree().change_scene_to_packed(CENA_PRINCIPAL)
	if erro != OK:
		_mudanca_em_andamento = false
		push_error("Nao foi possivel iniciar a partida: %s" % error_string(erro))


func _eh_entrada_de_avanco(evento: InputEvent) -> bool:
	if evento is InputEventKey:
		var tecla := evento as InputEventKey
		return tecla.pressed and not tecla.echo
	if evento is InputEventMouseButton:
		var clique := evento as InputEventMouseButton
		return clique.pressed and clique.button_index == MOUSE_BUTTON_LEFT
	return false
