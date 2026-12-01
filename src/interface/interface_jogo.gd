class_name InterfaceJogo
extends Control

signal avancar_rodada_pressionado
signal sinergias_info_pressionado

@export var duracao_mensagem: float = 3.0

var _estado: EstadoJogo

@onready var rotulo_rodada: Label = %RotuloRodada
@onready var rotulo_creditos: Label = %RotuloCreditos
@onready var rotulo_poluicao: Label = %RotuloPoluicao
@onready var botao_avancar: Button = %BotaoAvancar
@onready var rotulo_resumo: Label = %RotuloResumo
@onready var rotulo_mensagem: Label = %RotuloMensagem
@onready var painel_rodape: PanelContainer = %PainelRodape
@onready var timer_mensagem: Timer = %TimerMensagem
@onready var lista_sinergias: VBoxContainer = %ListaSinergias
@onready var botao_info_sinergias: Button = %BotaoInfoSinergias


func _ready() -> void:
	botao_avancar.pressed.connect(_ao_pressionar_avancar)
	botao_info_sinergias.pressed.connect(_ao_pressionar_info_sinergias)
	timer_mensagem.one_shot = true
	timer_mensagem.timeout.connect(_ao_expirar_mensagem)
	rotulo_resumo.text = ""
	rotulo_mensagem.text = ""
	_atualizar_visibilidade_rodape()


func vincular_estado(estado: EstadoJogo) -> void:
	if _estado != null:
		_estado.creditos_alterados.disconnect(_exibir_creditos)
		_estado.poluicao_alterada.disconnect(_exibir_poluicao)
		_estado.rodada_alterada.disconnect(_exibir_rodada)
		_estado.situacao_alterada.disconnect(_ao_alterar_situacao)
		_estado.sinergias_alteradas.disconnect(_exibir_sinergias)
	_estado = estado

	_exibir_creditos(estado.creditos)
	_exibir_poluicao(estado.poluicao)
	_exibir_rodada(estado.rodada)
	_ao_alterar_situacao(estado.situacao)
	_exibir_sinergias(estado.resumo_sinergias)

	estado.creditos_alterados.connect(_exibir_creditos)
	estado.poluicao_alterada.connect(_exibir_poluicao)
	estado.rodada_alterada.connect(_exibir_rodada)
	estado.situacao_alterada.connect(_ao_alterar_situacao)
	estado.sinergias_alteradas.connect(_exibir_sinergias)


func mostrar_resultado_rodada(resultado: ResultadoRodada) -> void:
	var resumo := "Rodada %d: +%.0f gerada, -%.0f removida, %d árvore(s) morta(s), +%d créditos" % [
		resultado.numero_rodada,
		resultado.poluicao_gerada,
		resultado.poluicao_removida,
		resultado.mortas,
		resultado.creditos_ganhos,
	]
	if resultado.sinergias_ativas.size() > 0:
		resumo += " | Sinergias: %s" % ", ".join(resultado.sinergias_ativas)
	rotulo_resumo.text = resumo
	_atualizar_visibilidade_rodape()


func mostrar_mensagem(texto: String) -> void:
	rotulo_mensagem.text = texto
	_atualizar_visibilidade_rodape()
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
		var numero_rodada: int = _estado.rodada if _estado != null else 1
		rotulo_resumo.text = "Rodada %d — Selecione uma semente na loja e clique no tabuleiro para plantar." % numero_rodada
		rotulo_mensagem.text = ""
		_atualizar_visibilidade_rodape()


func _ao_pressionar_avancar() -> void:
	avancar_rodada_pressionado.emit()


func _ao_pressionar_info_sinergias() -> void:
	sinergias_info_pressionado.emit()


func _ao_expirar_mensagem() -> void:
	rotulo_mensagem.text = ""
	_atualizar_visibilidade_rodape()


func _atualizar_visibilidade_rodape() -> void:
	if painel_rodape == null:
		return
	var tem_mensagem := not rotulo_mensagem.text.is_empty()
	var tem_resumo := not rotulo_resumo.text.is_empty()
	rotulo_mensagem.visible = tem_mensagem
	rotulo_resumo.visible = tem_resumo
	painel_rodape.visible = tem_mensagem or tem_resumo


func _exibir_sinergias(resumo: ResumoSinergias) -> void:
	if lista_sinergias == null:
		return

	for filho: Node in lista_sinergias.get_children():
		filho.queue_free()

	if resumo == null:
		_adicionar_item_sinergia("Plante árvores para ativar sinergias.", Color(0.42, 0.36, 0.28))
		return

	var exibidas: int = 0
	for estado_sinergia: EstadoSinergia in resumo.ativas:
		var texto := "%s (%s)\n%s" % [
			estado_sinergia.dados.nome,
			estado_sinergia.texto_progresso(),
			estado_sinergia.texto_efeito(),
		]
		_adicionar_item_sinergia(texto, Color(0.16, 0.36, 0.12), estado_sinergia.formatar_tooltip())
		exibidas += 1

	for estado_sinergia: EstadoSinergia in resumo.estados:
		if estado_sinergia.esta_ativa() or estado_sinergia.contagem_atual <= 0:
			continue
		var texto := "%s (%s)" % [
			estado_sinergia.dados.nome,
			estado_sinergia.texto_progresso(),
		]
		_adicionar_item_sinergia(texto, Color(0.42, 0.36, 0.28), estado_sinergia.formatar_tooltip())
		exibidas += 1

	if exibidas == 0:
		_adicionar_item_sinergia("Plante árvores para ativar sinergias.", Color(0.42, 0.36, 0.28))


func _adicionar_item_sinergia(texto: String, cor: Color, tooltip: String = "") -> void:
	var rotulo := Label.new()
	rotulo.text = texto
	rotulo.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if tooltip.is_empty():
		rotulo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	else:
		rotulo.tooltip_text = tooltip
		rotulo.mouse_filter = Control.MOUSE_FILTER_PASS
	rotulo.add_theme_font_size_override(&"font_size", 14)
	rotulo.add_theme_color_override(&"font_color", cor)
	lista_sinergias.add_child(rotulo)
