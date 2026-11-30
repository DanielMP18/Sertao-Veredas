extends Control

const CONFIG_JOGO := preload("res://dados/config_jogo.tres")

var estado: EstadoJogo = EstadoJogo.new()

@onready var interface: InterfaceJogo = $InterfaceJogo


func _ready() -> void:
	estado.reiniciar(CONFIG_JOGO)
	interface.vincular_estado(estado)
	interface.avancar_rodada_pressionado.connect(_simular_rodada)


func _simular_rodada() -> void:
	var resultado: ResultadoRodada = ResultadoRodada.new()
	resultado.numero_rodada = estado.rodada
	resultado.poluicao_gerada = 10.0
	resultado.poluicao_removida = 5.0
	resultado.mortas = 0
	resultado.creditos_ganhos = 6
	interface.mostrar_resultado_rodada(resultado)

	estado.poluicao += 5.0
	estado.creditos += 6
	estado.rodada += 1
	interface.mostrar_mensagem("Mensagem de teste")

	if estado.rodada > 3:
		estado.situacao = EstadoJogo.Situacao.DERROTA