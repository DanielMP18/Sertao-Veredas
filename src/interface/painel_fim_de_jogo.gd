class_name PainelFimDeJogo
extends Control

signal reinicio_pressionado

@onready var titulo: Label = %Titulo
@onready var mensagem: Label = %Mensagem
@onready var botao_reiniciar: Button = %BotaoReiniciar


func _ready() -> void:
	hide()
	botao_reiniciar.pressed.connect(_ao_pressionar_reiniciar)


func mostrar_resumo(vitoria: bool, rodada_final: int) -> void:
	if vitoria:
		titulo.text = "Vitória!"
		mensagem.text = "Você zerou a poluição na rodada %d!" % rodada_final
	else:
		titulo.text = "Fim de jogo"
		mensagem.text = "Todas as árvores morreram na rodada %d" % rodada_final
	show()
	botao_reiniciar.grab_focus()


func _ao_pressionar_reiniciar() -> void:
	hide()
	reinicio_pressionado.emit()
