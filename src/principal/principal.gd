extends Node

const CONFIG_JOGO := preload("res://dados/config_jogo.tres")
const CATALOGO := preload("res://dados/arvores/catalogo_arvores.tres")
const CATALOGO_SINERGIAS := preload("res://dados/sinergias/catalogo_sinergias.tres")
const CEUS: Array[Texture2D] = [
	preload("res://assets/arte/cenario/ceu_limpo.png"),
	preload("res://assets/arte/cenario/ceu_baixa.png"),
	preload("res://assets/arte/cenario/ceu_media.png"),
	preload("res://assets/arte/cenario/ceu_alta.png"),
]
# Escurece a fábrica para combinar com a névoa de cada nível de poluição.
const TONS_FABRICA: Array[Color] = [
	Color(1.0, 1.0, 1.0),
	Color(0.93, 0.91, 0.86),
	Color(0.84, 0.79, 0.70),
	Color(0.70, 0.62, 0.52),
]

@onready var gerenciador: GerenciadorJogo = $GerenciadorJogo
@onready var tabuleiro: Tabuleiro = $Tabuleiro
@onready var interface: InterfaceJogo = $CamadaInterface/InterfaceJogo
@onready var loja: PainelLoja = $CamadaInterface/PainelLoja
@onready var modal_sinergias: ModalSinergias = $CamadaInterface/ModalSinergias
@onready var painel_fim: PainelFimDeJogo = $CamadaInterface/PainelFimDeJogo
@onready var ceu: TextureRect = $Fundo/Ceu
@onready var fabrica: AnimatedSprite2D = $Fundo/Fabrica


func _ready() -> void:
	gerenciador.configurar(CONFIG_JOGO, tabuleiro, CATALOGO, CATALOGO_SINERGIAS)
	loja.configurar(CATALOGO)
	modal_sinergias.configurar(CATALOGO_SINERGIAS, CATALOGO)
	interface.vincular_estado(gerenciador.estado)
	loja.atualizar_disponibilidade(gerenciador.estado.creditos)

	loja.arvore_escolhida.connect(gerenciador.selecionar_arvore)
	tabuleiro.celula_pressionada.connect(gerenciador.tentar_plantar)
	interface.avancar_rodada_pressionado.connect(gerenciador.avancar_rodada)
	interface.sinergias_info_pressionado.connect(modal_sinergias.abrir)
	gerenciador.plantio_falhou.connect(interface.mostrar_mensagem)
	gerenciador.rodada_resolvida.connect(interface.mostrar_resultado_rodada)
	gerenciador.jogo_finalizado.connect(painel_fim.mostrar_resumo)
	painel_fim.reinicio_pressionado.connect(gerenciador.reiniciar)
	gerenciador.estado.creditos_alterados.connect(loja.atualizar_disponibilidade)
	gerenciador.estado.arvore_selecionada_alterada.connect(loja.definir_selecionada)
	gerenciador.estado.poluicao_alterada.connect(atualizar_fundo)
	atualizar_fundo(gerenciador.estado.poluicao)


func atualizar_fundo(poluicao: float) -> void:
	var fracao := clampf(poluicao / CONFIG_JOGO.poluicao_inicial, 0.0, 1.0)
	var nivel := int(ceil(fracao * 3.0))
	ceu.texture = CEUS[nivel]
	fabrica.modulate = TONS_FABRICA[nivel]
