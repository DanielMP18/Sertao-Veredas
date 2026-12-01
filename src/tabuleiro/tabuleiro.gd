class_name Tabuleiro
extends Control

signal celula_pressionada(indice: int)

@export var colunas: int = 3
@export var linhas: int = 3
@export var cena_celula: PackedScene

var _celulas: Array[Celula] = []

@onready var _grade: GridContainer = %Grade


func _ready() -> void:
	_grade.columns = colunas
	for indice_celula: int in colunas * linhas:
		var celula: Celula = cena_celula.instantiate()
		celula.configurar(indice_celula)
		celula.clicada.connect(_ao_clicar_celula)
		_grade.add_child(celula)
		_celulas.append(celula)


func plantar_arvore(indice: int, arvore: ArvorePlantada) -> bool:
	if not celula_vazia(indice):
		return false
	_celulas[indice].definir_arvore(arvore)
	return true


func celula_vazia(indice: int) -> bool:
	if not _indice_valido(indice):
		return false
	return _celulas[indice].esta_vazia()


func obter_arvores() -> Array[ArvorePlantada]:
	var arvores: Array[ArvorePlantada] = []
	for celula: Celula in _celulas:
		var arvore := celula.obter_arvore()
		if arvore != null and not arvore.esta_morta():
			arvores.append(arvore)
	return arvores


func aplicar_dano(quantidade: float, resumo_sinergias: ResumoSinergias = null) -> Array[ArvorePlantada]:
	var mortas: Array[ArvorePlantada] = []
	if quantidade <= 0.0:
		return mortas

	for celula: Celula in _celulas:
		var arvore := celula.obter_arvore()
		if arvore == null:
			continue
		var multiplicador: float = 1.0
		if resumo_sinergias != null and arvore.dados != null:
			multiplicador = resumo_sinergias.obter_multiplicador_dano(arvore.dados.id)
		arvore.receber_dano(quantidade * multiplicador)
		if arvore.esta_morta():
			celula.remover_arvore()
			mortas.append(arvore)
	return mortas


func quantidade_arvores() -> int:
	return obter_arvores().size()


func limpar() -> void:
	for celula: Celula in _celulas:
		celula.remover_arvore()


func _indice_valido(indice: int) -> bool:
	return indice >= 0 and indice < _celulas.size()


func _ao_clicar_celula(indice: int) -> void:
	celula_pressionada.emit(indice)
