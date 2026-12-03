extends SceneTree

const SPLASH_SCENE_PATH: String = "res://scenes/menus/boot_splash.tscn"
const MENU_SCENE_NAME: String = "MainMenu"
const WAIT_FOR_TRANSITION_SECONDS: float = 5.25


func _initialize() -> void:
	call_deferred("_run_boot_splash_test")


func _run_boot_splash_test() -> void:
	var splash_resource: Resource = ResourceLoader.load(SPLASH_SCENE_PATH)
	var splash_scene: PackedScene = splash_resource as PackedScene
	if splash_scene == null:
		push_error("No se pudo cargar la escena de presentación.")
		quit(1)
		return
	var splash_instance: Control = splash_scene.instantiate() as Control
	if splash_instance == null:
		push_error("La escena de presentación no tiene un nodo raíz Control.")
		quit(1)
		return
	root.add_child(splash_instance)
	current_scene = splash_instance
	await create_timer(WAIT_FOR_TRANSITION_SECONDS).timeout
	if current_scene == null or current_scene.name != MENU_SCENE_NAME:
		push_error("La pantalla de presentación no llegó al menú principal dentro del plazo esperado.")
		quit(1)
		return
	var second_splash: Control = splash_scene.instantiate() as Control
	if second_splash == null:
		push_error("No se pudo volver a crear la portada para probar su omisión.")
		quit(1)
		return
	root.add_child(second_splash)
	var first_menu: Node = current_scene
	current_scene = second_splash
	if first_menu != null:
		first_menu.queue_free()
	await process_frame
	await create_timer(0.35).timeout
	var ready_to_skip: bool = bool(second_splash.get("_menu_ready"))
	if not ready_to_skip:
		push_error("El menú no estuvo listo para aceptar la omisión.")
		quit(1)
		return
	var skip_event: InputEventKey = InputEventKey.new()
	skip_event.pressed = true
	skip_event.keycode = KEY_SPACE
	second_splash.call("_unhandled_input", skip_event)
	await create_timer(0.75).timeout
	if current_scene == null or current_scene.name != MENU_SCENE_NAME:
		push_error("Enter/Espacio no omitió la presentación después de cargar el menú.")
		quit(1)
		return
	print("PASS: inicio natural en menos de 5.25 s, omisión con Espacio y menú sin repetición.")
	quit(0)
