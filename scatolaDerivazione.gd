extends BaseOverlay
@onready var buco_tl: Sprite2D = $PanelContainer/buco_tl
@onready var buco_tr: Sprite2D = $PanelContainer/buco_tr
@onready var buco_bl: Sprite2D = $PanelContainer/buco_bl
@onready var buco_br: Sprite2D = $PanelContainer/buco_br
@onready var scatola_chiusa: Sprite2D = $PanelContainer/ScatolaChiusa
@onready var scatola_aperta: Sprite2D = $PanelContainer/ScatolaAperta
@onready var button_coperchio: Button = $button_coperchio

var openTexture: Texture2D
var closedTexture: Texture2D
var nodoID: String
var isOpen: bool = false
var viti: int = 4

func _ready() -> void:
	button_coperchio.disabled = true

# Funzioni momentanee, da verificare se ho in mano il cacciavite
func _on_button_tl_pressed() -> void:
	# if ho cacciavite in mano
	buco_tl.visible = !buco_tl.visible
	if (buco_tl.visible):
		viti -= 1
	else:
		viti += 1
	aggiorna()

func _on_button_tr_pressed() -> void:
	# if ho cacciavite in mano
	buco_tr.visible = !buco_tr.visible
	if (buco_tr.visible):
		viti -= 1
	else:
		viti += 1
	aggiorna()

func _on_button_bl_pressed() -> void:
	# if ho cacciavite in mano
	buco_bl.visible = !buco_bl.visible
	if (buco_bl.visible):
		viti -= 1
	else:
		viti += 1
	aggiorna()

func _on_button_br_pressed() -> void:
	# if ho cacciavite in mano
	buco_br.visible = !buco_br.visible
	if (buco_br.visible):
		viti -= 1
	else:
		viti += 1
	aggiorna()

func inizializza(dati: Dictionary) -> void:
	nodoID = dati.get("nodo_id", "")
	openTexture = dati.get("texture_aperta", null)
	aggiorna()

func aggiorna() -> void:
	if openTexture != null:
		scatola_aperta.texture = openTexture
	
	if viti == 0:
		button_coperchio.disabled = false
		button_coperchio.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	else: 
		button_coperchio.disabled = true
		button_coperchio.mouse_default_cursor_shape = Control.CURSOR_ARROW
	
	if not isOpen:
		scatola_chiusa.visible = true
		scatola_aperta.visible = false
	else:
		scatola_aperta.visible = true
		scatola_chiusa.visible = false
		buco_bl.visible = false
		buco_br.visible = false
		buco_tl.visible = false
		buco_tr.visible = false
	
	var nodo := ImpiantiManager.elettrico.ricercaNodo(nodoID) as NodoElettrico
	if nodo != null and nodo.status != NodoElettrico.Status.SANO:
		if not nodo.is_scoperto:
			nodo.is_scoperto = true
			EventBus.guasto_scoperto.emit("ELETTRICO", nodo.id, "Guasto rilevato in: " + nodo.nome)

func _on_button_coperchio_pressed() -> void:
	isOpen = true
	aggiorna()

func _on_button_chiudi_pressed() -> void:
	chiudi()
