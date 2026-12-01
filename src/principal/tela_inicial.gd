extends Control

const CENA_ABERTURA: PackedScene = preload("res://src/principal/tela_abertura.tscn")

@onready var _botao_iniciar: Button = %BotaoIniciar
@onready var _botao_sair: Button = %BotaoSair


func _ready() -> void:
	_botao_iniciar.pressed.connect(_ao_iniciar)
	_botao_sair.pressed.connect(_ao_sair)
	_botao_iniciar.grab_focus()


func _ao_iniciar() -> void:
	var erro := get_tree().change_scene_to_packed(CENA_ABERTURA)
	if erro != OK:
		push_error("Nao foi possivel abrir a introducao: %s" % error_string(erro))


func _ao_sair() -> void:
	get_tree().quit()
