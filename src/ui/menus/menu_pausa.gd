extends CanvasLayer
## Schermata di pausa di HomeDIY: 

const SCENA_MENU := "res://src/ui/menus/menu_iniziale.tscn"

@onready var riprendi: Button = $Centro/Menu/Riprendi

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  
	visible = false


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):  # "ui_cancel" = tasto Esc
		return
	if _siamoNelMenu():
		return
	# 2. Se c'è un overlay aperto (e non siamo già in pausa), lascia gestire ESC a OverlayManager
	if not get_tree().paused and OverlayManager.isOpen():
		return
	_impostaPausa(not visible)
	get_viewport().set_input_as_handled()


func _siamoNelMenu() -> bool:
	var scena := get_tree().current_scene
	return scena != null and scena.scene_file_path == SCENA_MENU


func _impostaPausa(attiva: bool) -> void:
	visible = attiva
	get_tree().paused = attiva
	if attiva:
		riprendi.grab_focus()


func _onRiprendiPressed() -> void:
	_impostaPausa(false)


func _onTornaAlMenuPressed() -> void:
	_impostaPausa(false)
	get_tree().change_scene_to_file(SCENA_MENU)


func _onEsciPressed() -> void:
	get_tree().quit()
