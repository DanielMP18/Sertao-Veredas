extends Control

const CATALOGO: CatalogoArvores = preload("res://dados/arvores/catalogo_arvores.tres")

@onready var _campo_creditos: SpinBox = $Margem/Organizacao/Controles/CampoCreditos
@onready var _botao_aplicar: Button = $Margem/Organizacao/Controles/BotaoAplicar
@onready var _botao_limpar: Button = $Margem/Organizacao/Controles/BotaoLimpar
@onready var _rotulo_status: Label = $Margem/Organizacao/RotuloStatus
@onready var _painel_loja: PainelLoja = $Margem/Organizacao/PainelLoja


func _ready() -> void:
	_painel_loja.configurar(CATALOGO)
	_painel_loja.arvore_escolhida.connect(_ao_escolher_arvore)
	_botao_aplicar.pressed.connect(_ao_aplicar_creditos)
	_campo_creditos.value_changed.connect(_ao_alterar_creditos)
	_botao_limpar.pressed.connect(_ao_limpar_selecao)
	_aplicar_creditos(int(_campo_creditos.value))


func _ao_escolher_arvore(dados: DadosArvore) -> void:
	if dados == null:
		return
	_painel_loja.definir_selecionada(dados)
	_rotulo_status.text = "Árvore selecionada: %s (custo: %d)" % [dados.nome, dados.custo]
	print("Teste PainelLoja - árvore selecionada: %s (id: %s, custo: %d)" % [
		dados.nome,
		str(dados.id),
		dados.custo,
	])


func _ao_aplicar_creditos() -> void:
	_aplicar_creditos(int(_campo_creditos.value))


func _ao_alterar_creditos(valor: float) -> void:
	_aplicar_creditos(int(valor))


func _aplicar_creditos(creditos: int) -> void:
	_painel_loja.atualizar_disponibilidade(creditos)
	print("Teste PainelLoja - créditos simulados: %d" % creditos)


func _ao_limpar_selecao() -> void:
	_painel_loja.definir_selecionada(null)
	_rotulo_status.text = "Nenhuma árvore selecionada."
	print("Teste PainelLoja - seleção limpa.")
