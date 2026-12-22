extends CanvasLayer
## Schermata di pausa di HomeDIY: si apre/chiude con il tasto Esc durante il gioco.
## Viene aggiunta in automatico dal menù iniziale quando premi "Nuova partita".

const SCENA_MENU := "res://menu/menu_iniziale.tscn"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS  # continua a funzionare anche a gioco in pausa
	visible = false


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_action_pressed("ui_cancel"):  # "ui_cancel" = tasto Esc
		return
	if _siamo_nel_menu():
		return  # nel menù iniziale Esc non fa nulla
	_imposta_pausa(not visible)
	get_viewport().set_input_as_handled()


func _siamo_nel_menu() -> bool:
	var scena := get_tree().current_scene
	return scena != null and scena.scene_file_path == SCENA_MENU


func _imposta_pausa(attiva: bool) -> void:
	visible = attiva
	get_tree().paused = attiva
	if attiva:
		$Centro/Menu/Riprendi.grab_focus()


func _on_riprendi_pressed() -> void:
	_imposta_pausa(false)


func _on_torna_al_menu_pressed() -> void:
	_imposta_pausa(false)
	get_tree().change_scene_to_file(SCENA_MENU)


func _on_esci_pressed() -> void:
	get_tree().quit()
