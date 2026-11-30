extends Node

const CONFIG_JOGO := preload("res://dados/config_jogo.tres")
const CATALOGO := preload("res://dados/arvores/catalogo_arvores.tres")

@onready var gerenciador: GerenciadorJogo = $GerenciadorJogo
@onready var tabuleiro: Tabuleiro = $Tabuleiro
@onready var interface: InterfaceJogo = $CamadaInterface/InterfaceJogo
@onready var loja: PainelLoja = $CamadaInterface/PainelLoja
@onready var painel_fim: PainelFimDeJogo = $CamadaInterface/PainelFimDeJogo


func _ready() -> void:
	gerenciador.configurar(CONFIG_JOGO, tabuleiro, CATALOGO)
	loja.configurar(CATALOGO)
	interface.vincular_estado(gerenciador.estado)
	loja.atualizar_disponibilidade(gerenciador.estado.creditos)

	loja.arvore_escolhida.connect(gerenciador.selecionar_arvore)
	tabuleiro.celula_pressionada.connect(gerenciador.tentar_plantar)
	interface.avancar_rodada_pressionado.connect(gerenciador.avancar_rodada)
	gerenciador.plantio_falhou.connect(interface.mostrar_mensagem)
	gerenciador.rodada_resolvida.connect(interface.mostrar_resultado_rodada)
	gerenciador.jogo_finalizado.connect(painel_fim.mostrar_resumo)
	painel_fim.reinicio_pressionado.connect(gerenciador.reiniciar)
	gerenciador.estado.creditos_alterados.connect(loja.atualizar_disponibilidade)
	gerenciador.estado.arvore_selecionada_alterada.connect(loja.definir_selecionada)