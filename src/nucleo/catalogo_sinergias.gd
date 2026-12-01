class_name CatalogoSinergias
extends Resource

@export var sinergias: Array[DadosSinergia] = []
@export_range(0.1, 1.0, 0.05) var multiplicador_dano_minimo: float = 0.35
