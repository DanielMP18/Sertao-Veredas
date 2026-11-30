extends Control

var _vitoria: bool = true

@onready var painel: PainelFimDeJogo = $PainelFimDeJogo


func _ready() -> void:
	painel.reinicio_pressionado.connect(_ao_reiniciar)
	painel.mostrar_resumo(_vitoria, 18)


func _ao_reiniciar() -> void:
	print("reinicio_pressionado recebido")
	_vitoria = not _vitoria
	await get_tree().create_timer(1.0).timeout
	painel.mostrar_resumo(_vitoria, 7)