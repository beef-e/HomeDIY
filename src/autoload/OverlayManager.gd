extends CanvasLayer

var sfondo_oscurato: ColorRect
var pila_overlay: Array[BaseOverlay] = []

func _ready() -> void:
	layer = 3
	sfondo_oscurato = ColorRect.new()
	sfondo_oscurato.color = Color(0.0, 0.0, 0.0, 0.65)
	sfondo_oscurato.set_anchors_preset(Control.PRESET_FULL_RECT)
	sfondo_oscurato.mouse_filter = Control.MOUSE_FILTER_STOP 
	sfondo_oscurato.visible = false
	
	# Permette di chiudere il close-up anche cliccando fuori dal pannello centrale
	sfondo_oscurato.gui_input.connect(_on_sfondo_gui_input)
	add_child(sfondo_oscurato)
	
func apriOverlay(scena: PackedScene, dati: Dictionary = {}) -> void:
	if scena == null:
		push_warning("OverlayManager: tentativo di aprire una scena nulla.")
		return
	
	# Nasconde temporaneamente l'eventuale overlay precedente nella pila
	if not pila_overlay.is_empty():
		pila_overlay.back().visible = false
	
	var istanza := scena.instantiate() as BaseOverlay
	if istanza == null:
		push_error("OverlayManager: la radice della scena deve estendere BaseOverlay.")
		return
	
	sfondo_oscurato.visible = true
	add_child(istanza)
	istanza.inizializza(dati)
	pila_overlay.append(istanza)
	
func chiudiCorrente() -> void:
	if pila_overlay.is_empty():
		return
	
	var ultimo: BaseOverlay = pila_overlay.pop_back()
	ultimo.queue_free()
	
	if pila_overlay.is_empty():
		sfondo_oscurato.visible = false
	else:
		# Ripristina l'overlay sottostante
		pila_overlay.back().visible = true
	
func isOpen() -> bool:
	return not pila_overlay.is_empty()

func _on_sfondo_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		chiudiCorrente()

func getFirstScene() -> BaseOverlay:
	if pila_overlay.is_empty():
		return null
	return pila_overlay.back()

func closeAll() -> void:
	while not pila_overlay.is_empty():
		pila_overlay.pop_back().queue_free()
	sfondo_oscurato.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused or not isOpen():
		return
	if isOpen() and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			chiudiCorrente()
			get_viewport().set_input_as_handled()
	
	
	
	
	
	
	
	
	
	
	
	
