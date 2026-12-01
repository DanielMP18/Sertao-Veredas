class_name GerenciadorJogo
extends Node

signal plantio_falhou(motivo: String)
signal rodada_resolvida(resultado: ResultadoRodada)
signal jogo_finalizado(vitoria: bool, rodada_final: int)

var estado: EstadoJogo

var _config: ConfigJogo
var _tabuleiro: Tabuleiro
var _catalogo: CatalogoArvores
var _sistema_poluicao: SistemaPoluicao
var _sistema_sinergias: SistemaSinergias
var _ja_plantou_arvore: bool = false


func configurar(
	config: ConfigJogo,
	tabuleiro: Tabuleiro,
	catalogo: CatalogoArvores,
	catalogo_sinergias: CatalogoSinergias = null
) -> void:
	_config = config
	_tabuleiro = tabuleiro
	_catalogo = catalogo
	_sistema_poluicao = SistemaPoluicao.new(config)
	_sistema_sinergias = SistemaSinergias.new(catalogo_sinergias)
	estado = EstadoJogo.new()
	estado.reiniciar(config)
	_atualizar_sinergias()


func selecionar_arvore(dados: DadosArvore) -> void:
	estado.arvore_selecionada = dados


func tentar_plantar(indice_celula: int) -> bool:
	if estado.situacao != EstadoJogo.Situacao.JOGANDO:
		plantio_falhou.emit("O jogo não está em andamento.")
		return false

	var dados: DadosArvore = estado.arvore_selecionada
	if dados == null:
		plantio_falhou.emit("Selecione uma semente primeiro.")
		return false

	if not _tabuleiro.celula_vazia(indice_celula):
		plantio_falhou.emit("Esta célula já está ocupada.")
		return false

	if estado.creditos < dados.custo:
		plantio_falhou.emit("Créditos ambientais insuficientes.")
		return false

	estado.creditos -= dados.custo
	if not _tabuleiro.plantar_arvore(indice_celula, ArvorePlantada.new(dados)):
		estado.creditos += dados.custo
		plantio_falhou.emit("Esta célula já está ocupada.")
		return false

	_ja_plantou_arvore = true
	_atualizar_sinergias()
	return true


func avancar_rodada() -> void:
	if estado.situacao != EstadoJogo.Situacao.JOGANDO:
		return

	var arvores := _tabuleiro.obter_arvores()
	var resumo := _avaliar_sinergias(arvores)
	var resultado := _sistema_poluicao.resolver_rodada(
		estado.poluicao,
		estado.rodada,
		arvores,
		resumo
	)
	estado.poluicao = resultado.poluicao_depois

	if resultado.poluicao_depois <= _config.limite_vitoria_poluicao:
		estado.situacao = EstadoJogo.Situacao.VITORIA
		rodada_resolvida.emit(resultado)
		jogo_finalizado.emit(true, estado.rodada)
		return

	var arvores_mortas := _tabuleiro.aplicar_dano(resultado.dano_por_arvore, resumo)
	resultado.mortas = arvores_mortas.size()
	estado.creditos += resultado.creditos_ganhos
	_atualizar_sinergias()
	rodada_resolvida.emit(resultado)
	estado.rodada += 1

	var sem_arvores := _tabuleiro.quantidade_arvores() == 0
	if sem_arvores and (
		_ja_plantou_arvore or estado.creditos < _catalogo.obter_menor_custo()
	):
		estado.situacao = EstadoJogo.Situacao.DERROTA
		jogo_finalizado.emit(false, estado.rodada - 1)


func reiniciar() -> void:
	if _tabuleiro != null:
		_tabuleiro.limpar()
	if estado != null:
		estado.reiniciar(_config)
	_ja_plantou_arvore = false
	_atualizar_sinergias()


func _avaliar_sinergias(arvores: Array[ArvorePlantada]) -> ResumoSinergias:
	if _sistema_sinergias == null:
		return ResumoSinergias.new()
	return _sistema_sinergias.avaliar(arvores)


func _atualizar_sinergias() -> void:
	if estado == null or _tabuleiro == null:
		return
	estado.resumo_sinergias = _avaliar_sinergias(_tabuleiro.obter_arvores())
