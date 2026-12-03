extends SceneTree

const MAIN_MENU_PATH: String = "res://scenes/menus/main_menu.tscn"
const LEVEL_SELECTOR_PATH: String = "res://scenes/menus/level_selector.tscn"

const EXPECTED_ACTIONS: Dictionary = {
	"NUEVA PARTIDA": &"_on_new_game",
	"CONTINUAR": &"_open_selector",
	"SELECCIONAR NIVEL": &"_open_selector",
	"CONTROLES": &"_show_controls",
	"OPCIONES": &"_show_options",
	"CRÉDITOS": &"_show_credits",
	"SALIR": &"_quit",
}

const CREDIT_NAMES: PackedStringArray = [
	"Samantha Bello Franco",
	"Edson Efrain Ramirez Sanchez",
	"Guillermo Diaz Bonilla",
	"Aldo Antonio Soto Torres",
]


func _initialize() -> void:
	call_deferred("_run_menu_checks")


func _run_menu_checks() -> void:
	var menu_resource: Resource = ResourceLoader.load(MAIN_MENU_PATH)
	var menu_scene: PackedScene = menu_resource as PackedScene
	if menu_scene == null:
		_fail("No se pudo cargar el menú principal.")
		return
	var menu: Node = menu_scene.instantiate()
	root.add_child(menu)
	await process_frame

	for caption: String in EXPECTED_ACTIONS:
		var button: Button = _find_button(menu, caption)
		if button == null:
			_fail("Falta el botón %s." % caption)
			return
		if not _has_action(button, menu, EXPECTED_ACTIONS[caption]):
			_fail("El botón %s no está conectado a su acción." % caption)
			return

	menu.call("_show_credits")
	await process_frame
	var credits_text: String = _collect_label_text(menu)
	for name: String in CREDIT_NAMES:
		if not credits_text.contains(name):
			_fail("Falta el crédito de %s." % name)
			return

	menu.call("_close_overlay")
	menu.call("_show_controls")
	await process_frame
	if not _collect_label_text(menu).contains("A/D o flechas"):
		_fail("El panel de controles no se abrió correctamente.")
		return

	menu.call("_close_overlay")
	menu.call("_show_options")
	await process_frame
	if menu.find_children("*", "HSlider", true, false).size() != 3:
		_fail("El panel de opciones no mostró los tres controles de audio.")
		return
	if menu.find_children("*", "CheckButton", true, false).size() != 1:
		_fail("El panel de opciones no mostró el ajuste de pantalla completa.")
		return
	for slider_node: Node in menu.find_children("*", "HSlider", true, false):
		var slider: HSlider = slider_node as HSlider
		if slider == null or slider.value_changed.get_connections().is_empty():
			_fail("Un control de audio no está conectado al guardado de opciones.")
			return
	var fullscreen: CheckButton = menu.find_children("*", "CheckButton", true, false)[0] as CheckButton
	if fullscreen == null or fullscreen.toggled.get_connections().is_empty():
		_fail("El cambio de pantalla no está conectado al guardado de opciones.")
		return

	var selector_resource: Resource = ResourceLoader.load(LEVEL_SELECTOR_PATH)
	var selector_scene: PackedScene = selector_resource as PackedScene
	if selector_scene == null:
		_fail("No se pudo cargar el mapa de campaña.")
		return
	var selector: Node = selector_scene.instantiate()
	root.add_child(selector)
	await process_frame
	var game_manager: Node = root.get_node_or_null("GameManager")
	if game_manager == null:
		_fail("No se encontró el gestor de progreso.")
		return
	var buttons_variant: Variant = selector.get("level_buttons")
	if not buttons_variant is Array:
		_fail("El mapa de campaña no generó una lista de nodos de nivel.")
		return
	var level_buttons: Array = buttons_variant
	if level_buttons.size() != 9:
		_fail("El mapa de campaña debe mostrar nueve nodos.")
		return
	for level_id: int in range(1, 10):
		var level_node: Button = selector.find_child("LevelNode%d" % level_id, true, false) as Button
		var level_scene_path: String = str(game_manager.call("get_level_scene", level_id))
		if level_node == null or level_scene_path.is_empty() or not ResourceLoader.exists(level_scene_path):
			_fail("El nivel %d no tiene nodo o escena conectada." % level_id)
			return
		selector.call("_select_level", level_id, false)
		var selected_play_button: Button = selector.get("play_button") as Button
		var should_be_available: bool = bool(game_manager.get("presentation_mode")) or bool(game_manager.call("is_level_available", level_id))
		if selected_play_button == null or selected_play_button.disabled == should_be_available:
			_fail("El estado del botón para el nivel %d no coincide con su desbloqueo." % level_id)
			return

	print("PASS: botones, señales, créditos, controles, opciones y nueve rutas del selector comprobados sin alterar el progreso.")
	quit(0)


func _find_button(parent: Node, caption: String) -> Button:
	for candidate: Node in parent.find_children("*", "Button", true, false):
		var button: Button = candidate as Button
		if button != null and button.text == caption:
			return button
	return null


func _has_action(button: Button, target: Object, method: StringName) -> bool:
	for connection: Dictionary in button.pressed.get_connections():
		var callback: Callable = connection.get("callable", Callable())
		if callback.get_object() == target and callback.get_method() == method:
			return true
	return false


func _collect_label_text(parent: Node) -> String:
	var result: String = ""
	for candidate: Node in parent.find_children("*", "Label", true, false):
		var label: Label = candidate as Label
		if label != null:
			result += label.text + "\n"
	return result


func _fail(message: String) -> void:
	push_error(message)
	quit(1)
