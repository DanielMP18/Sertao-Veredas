class_name DadosSinergia
extends Resource

enum Tipo { VERTICAL_ESPECIE, COMBINACAO_ESPECIES }
enum Alcance { TABULEIRO, PROPRIA_ESPECIE, ESPECIE_ALVO }

@export var id: StringName = &""
@export var nome: String = ""
@export_multiline var descricao: String = ""
@export var tipo: Tipo = Tipo.VERTICAL_ESPECIE
@export var especies_requeridas: Array[StringName] = []
@export var alcance: Alcance = Alcance.TABULEIRO
@export var especie_alvo: StringName = &""
@export var patamares: Array[PatamarSinergia] = []
