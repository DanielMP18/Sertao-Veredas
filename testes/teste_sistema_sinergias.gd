extends Node

const CATALOGO_SINERGIAS := preload("res://dados/sinergias/catalogo_sinergias.tres")
const DADOS_AROEIRA := preload("res://dados/arvores/aroeira.tres")
const DADOS_UMBURANA := preload("res://dados/arvores/umburana.tres")
const DADOS_BARAUNA := preload("res://dados/arvores/barauna.tres")
const CONFIG_JOGO := preload("res://dados/config_jogo.tres")


func _ready() -> void:
	var sistema := SistemaSinergias.new(CATALOGO_SINERGIAS)

	var vazio: Array[ArvorePlantada] = []
	var resumo_vazio := sistema.avaliar(vazio)
	assert(resumo_vazio.ativas.size() == 0)
	assert(is_equal_approx(resumo_vazio.obter_multiplicador_purificacao(&"aroeira"), 1.0))
	assert(is_equal_approx(resumo_vazio.obter_multiplicador_dano(&"barauna"), 1.0))
	assert(resumo_vazio.bonus_creditos == 0)

	var duas_umburanas: Array[ArvorePlantada] = [
		ArvorePlantada.new(DADOS_UMBURANA),
		ArvorePlantada.new(DADOS_UMBURANA),
	]
	var resumo_u2 := sistema.avaliar(duas_umburanas)
	assert(resumo_u2.ativas.size() == 1)
	assert(is_equal_approx(resumo_u2.obter_multiplicador_dano(&"aroeira"), 0.88))
	assert(is_equal_approx(resumo_u2.obter_multiplicador_dano(&"barauna"), 0.88))

	var quatro_umburanas: Array[ArvorePlantada] = [
		ArvorePlantada.new(DADOS_UMBURANA),
		ArvorePlantada.new(DADOS_UMBURANA),
		ArvorePlantada.new(DADOS_UMBURANA),
		ArvorePlantada.new(DADOS_UMBURANA),
	]
	var resumo_u4 := sistema.avaliar(quatro_umburanas)
	assert(is_equal_approx(resumo_u4.obter_multiplicador_dano(&"umburana"), 0.75))

	var duas_baraunas: Array[ArvorePlantada] = [
		ArvorePlantada.new(DADOS_BARAUNA),
		ArvorePlantada.new(DADOS_BARAUNA),
	]
	var resumo_b2 := sistema.avaliar(duas_baraunas)
	assert(is_equal_approx(resumo_b2.obter_multiplicador_purificacao(&"barauna"), 1.15))
	assert(is_equal_approx(resumo_b2.obter_multiplicador_purificacao(&"aroeira"), 1.0))

	var quatro_aroeiras: Array[ArvorePlantada] = [
		ArvorePlantada.new(DADOS_AROEIRA),
		ArvorePlantada.new(DADOS_AROEIRA),
		ArvorePlantada.new(DADOS_AROEIRA),
		ArvorePlantada.new(DADOS_AROEIRA),
	]
	var resumo_a4 := sistema.avaliar(quatro_aroeiras)
	assert(resumo_a4.bonus_creditos == 3)

	var abrigo: Array[ArvorePlantada] = [
		ArvorePlantada.new(DADOS_UMBURANA),
		ArvorePlantada.new(DADOS_BARAUNA),
	]
	var resumo_abrigo := sistema.avaliar(abrigo)
	assert(is_equal_approx(resumo_abrigo.obter_multiplicador_dano(&"barauna"), 0.75))
	assert(is_equal_approx(resumo_abrigo.obter_multiplicador_dano(&"umburana"), 1.0))

	var biodiversidade: Array[ArvorePlantada] = [
		ArvorePlantada.new(DADOS_AROEIRA),
		ArvorePlantada.new(DADOS_UMBURANA),
		ArvorePlantada.new(DADOS_BARAUNA),
	]
	var resumo_bio := sistema.avaliar(biodiversidade)
	assert(resumo_bio.bonus_creditos == 2)
	assert(is_equal_approx(resumo_bio.obter_multiplicador_purificacao(&"aroeira"), 1.12))
	assert(is_equal_approx(resumo_bio.obter_multiplicador_dano(&"umburana"), 0.90))
	assert(is_equal_approx(resumo_bio.obter_multiplicador_dano(&"barauna"), 0.90 * 0.75))

	var combo_teto: Array[ArvorePlantada] = [
		ArvorePlantada.new(DADOS_AROEIRA),
		ArvorePlantada.new(DADOS_UMBURANA),
		ArvorePlantada.new(DADOS_UMBURANA),
		ArvorePlantada.new(DADOS_UMBURANA),
		ArvorePlantada.new(DADOS_UMBURANA),
		ArvorePlantada.new(DADOS_BARAUNA),
	]
	var resumo_teto := sistema.avaliar(combo_teto)
	assert(is_equal_approx(resumo_teto.obter_multiplicador_dano(&"barauna"), 0.50625))

	var sistema_poluicao := SistemaPoluicao.new(CONFIG_JOGO)
	var resultado := sistema_poluicao.resolver_rodada(100.0, 1, biodiversidade, resumo_bio)
	var purificacao_esperada := (5.0 + 5.5 + 14.0) * 1.12
	assert(is_equal_approx(resultado.poluicao_removida, purificacao_esperada))
	assert(resultado.creditos_sinergias == 2)
	assert(resultado.sinergias_ativas.size() == 2)
	assert(resultado.creditos_ganhos == 5 + int(purificacao_esperada * 0.2) + 2)

	print("Teste SistemaSinergias: passou.")
	get_tree().quit()
