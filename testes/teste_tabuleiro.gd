extends Control

const AROEIRA: DadosArvore = preload("res://dados/arvores/aroeira.tres")
const DANO_DO_BOTAO: float = 10.0

@onready var _tabuleiro: Tabuleiro = $Margem/Organizacao/Tabuleiro
@onready var _botao_dano: Button = $Margem/Organizacao/Controles/BotaoDano
@onready var _botao_limpar: Button = $Margem/Organizacao/Controles/BotaoLimpar
@onready var _rotulo_status: Label = $Margem/Organizacao/RotuloStatus


func _ready() -> void:
	_tabuleiro.celula_pressionada.connect(_ao_pressionar_celula)
	_botao_dano.pressed.connect(_ao_aplicar_dano)
	_botao_limpar.pressed.connect(_ao_limpar)
	_executar_verificacoes()
	_atualizar_status("Clique numa célula para plantar uma aroeira.")


func _ao_pressionar_celula(indice: int) -> void:
	if _tabuleiro.plantar_arvore(indice, ArvorePlantada.new(AROEIRA)):
		_atualizar_status("Aroeira plantada na célula %d." % indice)
	else:
		_atualizar_status("A célula %d já está ocupada." % indice)


func _ao_aplicar_dano() -> void:
	var mortas := _tabuleiro.aplicar_dano(DANO_DO_BOTAO)
	_atualizar_status("Dano de %d aplicado. Árvores mortas: %d." % [int(DANO_DO_BOTAO), mortas.size()])


func _ao_limpar() -> void:
	_tabuleiro.limpar()
	_atualizar_status("Tabuleiro limpo.")


func _atualizar_status(texto: String) -> void:
	_rotulo_status.text = "%s Árvores vivas: %d." % [texto, _tabuleiro.quantidade_arvores()]
	print("Teste Tabuleiro - %s" % _rotulo_status.text)


func _executar_verificacoes() -> void:
	assert(_tabuleiro.quantidade_arvores() == 0, "O tabuleiro deve começar vazio.")
	assert(_tabuleiro.celula_vazia(0), "A célula 0 deve começar vazia.")
	assert(not _tabuleiro.celula_vazia(-1), "Índice negativo não é uma célula vazia.")
	assert(not _tabuleiro.celula_vazia(9), "Índice fora do tabuleiro não é uma célula vazia.")
	assert(not _tabuleiro.plantar_arvore(9, ArvorePlantada.new(AROEIRA)), "Não pode plantar fora do tabuleiro.")

	assert(_tabuleiro.plantar_arvore(0, ArvorePlantada.new(AROEIRA)), "Deve plantar numa célula vazia.")
	assert(not _tabuleiro.plantar_arvore(0, ArvorePlantada.new(AROEIRA)), "Não pode plantar numa célula ocupada.")
	assert(_tabuleiro.plantar_arvore(4, ArvorePlantada.new(AROEIRA)), "Deve plantar numa segunda célula.")
	assert(_tabuleiro.quantidade_arvores() == 2, "Devem existir 2 árvores.")

	assert(_tabuleiro.aplicar_dano(0.0).is_empty(), "Dano 0 não mata ninguém.")
	assert(_tabuleiro.aplicar_dano(DANO_DO_BOTAO).is_empty(), "Dano 10 não mata uma aroeira com vida 30.")
	assert(is_equal_approx(_tabuleiro.obter_arvores()[0].vida, AROEIRA.vida_maxima - DANO_DO_BOTAO), "A vida deve cair 10.")

	var mortas := _tabuleiro.aplicar_dano(AROEIRA.vida_maxima)
	assert(mortas.size() == 2, "Dano maior que a vida mata as 2 árvores.")
	assert(_tabuleiro.quantidade_arvores() == 0, "Árvores mortas saem do tabuleiro.")
	assert(_tabuleiro.celula_vazia(0) and _tabuleiro.celula_vazia(4), "As células das mortas ficam vazias.")

	_tabuleiro.plantar_arvore(1, ArvorePlantada.new(AROEIRA))
	_tabuleiro.plantar_arvore(2, ArvorePlantada.new(AROEIRA))
	_tabuleiro.limpar()
	assert(_tabuleiro.quantidade_arvores() == 0, "limpar() esvazia o tabuleiro.")

	print("Teste Tabuleiro - verificações automáticas concluídas.")
