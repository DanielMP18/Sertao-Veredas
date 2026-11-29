extends Node


func _ready() -> void:
	var config := ConfigJogo.new()
	config.poluicao_base_por_rodada = 10.0
	config.crescimento_poluicao_por_rodada = 2.0
	config.limite_vitoria_poluicao = 0.0
	config.dano_por_poluicao = 0.1
	config.creditos_por_rodada = 5
	config.creditos_por_poluicao_removida = 0.2
	var sistema := SistemaPoluicao.new(config)

	var sem_arvores: Array[ArvorePlantada] = []
	var sem_arvores_resultado := sistema.resolver_rodada(10.0, 1, sem_arvores)
	assert(is_equal_approx(sem_arvores_resultado.poluicao_gerada, 10.0))
	assert(is_equal_approx(sem_arvores_resultado.poluicao_depois, 20.0))
	assert(is_equal_approx(sem_arvores_resultado.dano_por_arvore, 2.0))

	var arvore_morta := _criar_arvore(30.0)
	arvore_morta.receber_dano(30.0)
	var so_arvores_mortas: Array[ArvorePlantada] = [arvore_morta]
	var resultado_arvores_mortas := sistema.resolver_rodada(10.0, 1, so_arvores_mortas)
	assert(is_equal_approx(resultado_arvores_mortas.poluicao_removida, 0.0))

	var arvores_insuficientes: Array[ArvorePlantada] = [_criar_arvore(4.0)]
	var resultado_insuficiente := sistema.resolver_rodada(10.0, 2, arvores_insuficientes)
	assert(is_equal_approx(resultado_insuficiente.poluicao_gerada, 12.0))
	assert(is_equal_approx(resultado_insuficiente.poluicao_removida, 4.0))
	assert(is_equal_approx(resultado_insuficiente.poluicao_depois, 18.0))
	assert(is_equal_approx(resultado_insuficiente.dano_por_arvore, 1.8))

	var mais_poluicao := sistema.resolver_rodada(20.0, 2, arvores_insuficientes)
	assert(is_equal_approx(mais_poluicao.dano_por_arvore, 2.8))
	assert(mais_poluicao.dano_por_arvore > resultado_insuficiente.dano_por_arvore)

	var arvores_suficientes: Array[ArvorePlantada] = [_criar_arvore(30.0)]
	var resultado_suficiente := sistema.resolver_rodada(10.0, 1, arvores_suficientes)
	assert(is_equal_approx(resultado_suficiente.poluicao_removida, 20.0))
	assert(is_equal_approx(resultado_suficiente.poluicao_depois, 0.0))
	assert(is_equal_approx(resultado_suficiente.dano_por_arvore, 0.0))
	assert(resultado_suficiente.creditos_ganhos == 9)

	print("Teste SistemaPoluicao: passou.")
	get_tree().quit()


func _criar_arvore(purificacao: float) -> ArvorePlantada:
	var dados := DadosArvore.new()
	dados.purificacao = purificacao
	return ArvorePlantada.new(dados)
