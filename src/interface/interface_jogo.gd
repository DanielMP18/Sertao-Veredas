class_name InterfaceJogo
extends Control

signal avancar_rodada_pressionado

@export var duracao_mensagem: float = 3.0

var _estado: EstadoJogo

@onready var rotulo_rodada: Label = %RotuloRodada
@onready var rotulo_creditos: Label = %RotuloCreditos
@onready var rotulo_poluicao: Label = %RotuloPoluicao
@onready var botao_avancar: Button = %BotaoAvancar
@onready var rotulo_resumo: Label = %RotuloResumo
@onready var rotulo_mensagem: Label = %RotuloMensagem
@onready var timer_mensagem: Timer = %TimerMensagem


func _ready() -> void:
	botao_avancar.pressed.connect(_ao_pressionar_avancar)
	timer_mensagem.one_shot = true
	timer_mensagem.timeout.connect(_ao_expirar_mensagem)
	rotulo_resumo.text = ""
	rotulo_mensagem.text = ""


func vincular_estado(estado: EstadoJogo) -> void:
	if _estado != null:
		_estado.creditos_alterados.disconnect(_exibir_creditos)
		_estado.poluicao_alterada.disconnect(_exibir_poluicao)
		_estado.rodada_alterada.disconnect(_exibir_rodada)
		_estado.situacao_alterada.disconnect(_ao_alterar_situacao)
	_estado = estado

	_exibir_creditos(estado.creditos)
	_exibir_poluicao(estado.poluicao)
	_exibir_rodada(estado.rodada)
	_ao_alterar_situacao(estado.situacao)

	estado.creditos_alterados.connect(_exibir_creditos)
	estado.poluicao_alterada.connect(_exibir_poluicao)
	estado.rodada_alterada.connect(_exibir_rodada)
	estado.situacao_alterada.connect(_ao_alterar_situacao)


func mostrar_resultado_rodada(resultado: ResultadoRodada) -> void:
	rotulo_resumo.text = "Rodada %d: +%.0f gerada, -%.0f removida, %d árvore(s) morta(s), +%d créditos" % [
		resultado.numero_rodada,
		resultado.poluicao_gerada,
		resultado.poluicao_removida,
		resultado.mortas,
		resultado.creditos_ganhos,
	]


func mostrar_mensagem(texto: String) -> void:
	rotulo_mensagem.text = texto
	timer_mensagem.start(duracao_mensagem)


func _exibir_creditos(valor: int) -> void:
	rotulo_creditos.text = "Créditos ambientais: %d" % valor


func _exibir_poluicao(valor: float) -> void:
	rotulo_poluicao.text = "Poluição de CO₂: %.0f" % valor


func _exibir_rodada(valor: int) -> void:
	rotulo_rodada.text = "Rodada: %d" % valor


func _ao_alterar_situacao(situacao: EstadoJogo.Situacao) -> void:
	var jogando: bool = situacao == EstadoJogo.Situacao.JOGANDO
	botao_avancar.disabled = not jogando
	if jogando:
		rotulo_resumo.text = ""
		rotulo_mensagem.text = ""


func _ao_pressionar_avancar() -> void:
	avancar_rodada_pressionado.emit()


func _ao_expirar_mensagem() -> void:
	rotulo_mensagem.text = ""
