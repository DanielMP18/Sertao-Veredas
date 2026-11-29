class_name PainelLoja
extends PanelContainer

signal arvore_escolhida(dados: DadosArvore)

const CENA_ITEM_PADRAO: PackedScene = preload("res://src/loja/item_loja.tscn")

@export var cena_item: PackedScene = CENA_ITEM_PADRAO

var _itens: Array[ItemLoja] = []

@onready var _lista_itens: Container = $Margem/Conteudo/ListaItens


func configurar(catalogo: CatalogoArvores) -> void:
	var container := _obter_lista_itens()
	assert(container != null, "PainelLoja precisa do no Margem/Conteudo/ListaItens.")

	_itens.clear()
	for filho in container.get_children():
		container.remove_child(filho)
		filho.queue_free()

	if catalogo == null:
		return

	var cena: PackedScene = cena_item if cena_item != null else CENA_ITEM_PADRAO
	for dados in catalogo.arvores:
		if dados == null:
			continue
		var item := cena.instantiate() as ItemLoja
		assert(item != null, "cena_item precisa instanciar um ItemLoja.")
		container.add_child(item)
		item.configurar(dados)
		item.escolhido.connect(_ao_escolher_item)
		_itens.append(item)


func atualizar_disponibilidade(creditos: int) -> void:
	for item in _itens:
		var dados: DadosArvore = item.obter_dados()
		if dados == null:
			continue
		item.definir_disponivel(creditos >= dados.custo)


func definir_selecionada(dados: DadosArvore) -> void:
	for item in _itens:
		item.definir_destaque(dados != null and item.obter_dados() == dados)


func _obter_lista_itens() -> Container:
	if _lista_itens == null:
		_lista_itens = get_node_or_null("Margem/Conteudo/ListaItens") as Container
	return _lista_itens


func _ao_escolher_item(dados: DadosArvore) -> void:
	arvore_escolhida.emit(dados)
