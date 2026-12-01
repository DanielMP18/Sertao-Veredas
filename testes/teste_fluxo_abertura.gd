extends SceneTree

const CENA_MENU: PackedScene = preload("res://src/principal/tela_inicial.tscn")
const CENA_ABERTURA: PackedScene = preload("res://src/principal/tela_abertura.tscn")
const CAMINHO_CENA_ABERTURA := "res://src/principal/tela_abertura.tscn"
const CAMINHO_CENA_PRINCIPAL := "res://src/principal/principal.tscn"


func _initialize() -> void:
	call_deferred("_executar")


func _executar() -> void:
	var erro := change_scene_to_packed(CENA_MENU)
	if erro != OK:
		push_error("Nao foi possivel carregar o menu.")
		quit(1)
		return

	await process_frame
	await process_frame
	var menu: Node = current_scene
	if menu == null:
		push_error("O menu nao ficou ativo.")
		quit(1)
		return

	menu.get_node("%BotaoIniciar").emit_signal("pressed")
	await process_frame
	await process_frame

	var tela: Node = current_scene
	if tela == null or tela.scene_file_path != CAMINHO_CENA_ABERTURA:
		push_error("O botao INICIAR deveria abrir a introducao.")
		quit(1)
		return

	var texto: RichTextLabel = tela.get_node("%TextoAbertura")
	var fontes: Label = tela.get_node("%Fontes")

	var tecla := InputEventKey.new()
	tecla.keycode = KEY_SPACE
	tecla.pressed = true
	Input.parse_input_event(tecla)
	await process_frame

	if not tela.get("_digitacao_finalizada"):
		push_error("A primeira tecla deveria completar a digitacao.")
		quit(1)
		return
	if texto.visible_characters != texto.get_total_character_count() or not fontes.visible:
		push_error("O texto completo e as fontes deveriam estar visiveis apos pular.")
		quit(1)
		return
	if current_scene != tela:
		push_error("A primeira tecla nao deveria iniciar a partida.")
		quit(1)
		return

	var segunda_tecla := InputEventKey.new()
	segunda_tecla.keycode = KEY_SPACE
	segunda_tecla.pressed = true
	Input.parse_input_event(segunda_tecla)
	await process_frame
	await process_frame

	if current_scene == null or current_scene.scene_file_path != CAMINHO_CENA_PRINCIPAL:
		push_error("A segunda tecla deveria iniciar a partida.")
		quit(1)
		return

	erro = change_scene_to_packed(CENA_ABERTURA)
	if erro != OK:
		push_error("Nao foi possivel repetir o fluxo de abertura.")
		quit(1)
		return
	await process_frame
	await process_frame

	var tela_com_clique: Node = current_scene
	var botao_iniciar: Button = tela_com_clique.get_node("%BotaoIniciar")
	var clique := InputEventMouseButton.new()
	clique.button_index = MOUSE_BUTTON_LEFT
	clique.pressed = true
	Input.parse_input_event(clique)
	await process_frame

	if not tela_com_clique.get("_digitacao_finalizada"):
		push_error("Um clique deveria completar a digitacao.")
		quit(1)
		return

	await create_timer(1.0).timeout
	if not botao_iniciar.visible:
		push_error("O botao INICIAR deveria aparecer apos a pausa.")
		quit(1)
		return

	var segundo_clique := InputEventMouseButton.new()
	segundo_clique.button_index = MOUSE_BUTTON_LEFT
	segundo_clique.pressed = true
	Input.parse_input_event(segundo_clique)
	await process_frame
	await process_frame

	if current_scene == null or current_scene.scene_file_path != CAMINHO_CENA_PRINCIPAL:
		push_error("Um segundo clique deveria iniciar a partida.")
		quit(1)
		return

	print("Teste do fluxo de abertura: passou.")
	quit()
