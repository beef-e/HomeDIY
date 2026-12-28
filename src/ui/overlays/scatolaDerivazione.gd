extends BaseOverlay
@onready var buco_tl: Sprite2D = $PanelContainer/buco_tl
@onready var buco_tr: Sprite2D = $PanelContainer/buco_tr
@onready var buco_bl: Sprite2D = $PanelContainer/buco_bl
@onready var buco_br: Sprite2D = $PanelContainer/buco_br
@onready var scatola_chiusa: Sprite2D = $PanelContainer/ScatolaChiusa
@onready var scatola_aperta: Sprite2D = $PanelContainer/ScatolaAperta
@onready var button_coperchio: Button = $button_coperchio
@onready var bottone_ripara_luci: Button = $bottoneRiparaLuci
@onready var bottone_ripara_prese: Button = $bottoneRiparaPrese
@onready var overlay_prese: Sprite2D = $PanelContainer/overlay_prese
@onready var overlay_luci: Sprite2D = $PanelContainer/overlay_luci


var openTexture: Texture2D
var closedTexture: Texture2D
var stanzaID: String
var isOpen: bool = false
var viti: int = 4
var dannoPreseOverlay: Texture2D
var dannoLuciOverlay: Texture2D
var nastroPreseOverlay: Texture2D
var nastroLuciOverlay: Texture2D

func _ready() -> void:
	button_coperchio.disabled = true
	bottone_ripara_luci.disabled = true
	bottone_ripara_prese.disabled = true
	bottone_ripara_luci.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottone_ripara_prese.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _on_button_tl_pressed() -> void:
	if(InventoryManager.getSelectedItem() != null and InventoryManager.getSelectedItem().id == "CACCIAVITE_CROCE"):
		EventBus.play_sfx.emit("vite_svita")
		buco_tl.visible = !buco_tl.visible
		if (buco_tl.visible):
			viti -= 1
		else:
			viti += 1
		aggiorna()
	else:
		EventBus.feedback_azione.emit("Mi serve il cacciavite a stella", true)

func _on_button_tr_pressed() -> void:
	if(InventoryManager.getSelectedItem() != null and InventoryManager.getSelectedItem().id == "CACCIAVITE_CROCE"):
		EventBus.play_sfx.emit("vite_svita")
		buco_tr.visible = !buco_tr.visible
		if (buco_tr.visible):
			viti -= 1
		else:
			viti += 1
		aggiorna()
	else:
		EventBus.feedback_azione.emit("Mi serve il cacciavite a stella", true)

func _on_button_bl_pressed() -> void:
	if(InventoryManager.getSelectedItem() != null and InventoryManager.getSelectedItem().id == "CACCIAVITE_CROCE"):
		EventBus.play_sfx.emit("vite_svita")
		buco_bl.visible = !buco_bl.visible
		if (buco_bl.visible):
			viti -= 1
		else:
			viti += 1
		aggiorna()
	else:
		EventBus.feedback_azione.emit("Mi serve il cacciavite a stella", true)

func _on_button_br_pressed() -> void:
	if(InventoryManager.getSelectedItem() != null and InventoryManager.getSelectedItem().id == "CACCIAVITE_CROCE"):
		EventBus.play_sfx.emit("vite_svita")
		buco_br.visible = !buco_br.visible
		if (buco_br.visible):
			viti -= 1
		else:
			viti += 1
		aggiorna()
	else:
		EventBus.feedback_azione.emit("Mi serve il cacciavite a stella", true)

func inizializza(dati: Dictionary) -> void:
	stanzaID = dati.get("stanza_id", "")
	openTexture = dati.get("texture_aperta", null)
	dannoPreseOverlay = dati.get("texture_prese", null)
	dannoLuciOverlay = dati.get("texture_luci", null)
	nastroLuciOverlay = dati.get("texture_nastro_luci", null)
	nastroPreseOverlay = dati.get("texture_nastro_prese", null)
	aggiorna()

func aggiorna() -> void:
	if openTexture != null:
		scatola_aperta.texture = openTexture
		overlay_prese.texture = dannoPreseOverlay
		overlay_luci.texture = dannoLuciOverlay
	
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
	
	var nodo := ImpiantiManager.elettrico.ricercaNodo(stanzaID + "_LUCI") as NodoElettrico
	if(nodo != null and nodo.condizione != NodoElettrico.Status.SANO):
		if isOpen:
			overlay_luci.visible = true
			bottone_ripara_luci.disabled = false
			bottone_ripara_luci.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			bottone_ripara_luci.mouse_filter = Control.MOUSE_FILTER_STOP
		if not nodo.scoperto:
			nodo.scoperto = true
			EventBus.guasto_scoperto.emit("ELETTRICO", nodo.id, "Guasto rilevato in: " + nodo.nome)
	else:
		nodo = ImpiantiManager.elettrico.ricercaNodo(stanzaID + "_PRESE") as NodoElettrico
		if(nodo != null and nodo.condizione != NodoElettrico.Status.SANO):
			if isOpen:
				overlay_prese.visible = true
				bottone_ripara_prese.disabled = false
				bottone_ripara_prese.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
				bottone_ripara_prese.mouse_filter = Control.MOUSE_FILTER_STOP
			if not nodo.scoperto:
				nodo.scoperto = true
				EventBus.guasto_scoperto.emit("ELETTRICO", nodo.id, "Guasto rilevato in: " + nodo.nome)
	
	

func _on_button_coperchio_pressed() -> void:
	isOpen = true
	aggiorna()

func _on_button_chiudi_pressed() -> void:
	chiudi()

func _on_bottone_ripara_luci_pressed() -> void:
	#IF non c'è corrente
	if(ImpiantiManager.elettrico.ricercaNodo(stanzaID + "_LUCI").tensione):
		EventBus.critical_failure.emit("Nel circuito c'è ancora corrente!", "Operare sempre su circuiti non alimentati")
		return
	if (ImpiantiManager.elettrico.ricercaNodo(stanzaID + "_LUCI").condizione != NodoElettrico.Status.SANO and InventoryManager.getSelectedItem().id == "NASTRO_ISOLANTE"):
		overlay_luci.texture = nastroLuciOverlay
		bottone_ripara_luci.disabled = true
		bottone_ripara_luci.mouse_default_cursor_shape = Control.CURSOR_ARROW
		bottone_ripara_luci.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ImpiantiManager.elettrico.ricercaNodo(stanzaID + "_LUCI").condizione = NodoElettrico.Status.SANO
		EventBus.riparazione_completata.emit("ELETTRICO", stanzaID + "_LUCI")
		# cambia la texture di overlayprese con quella del riparato e cambia condizione nodo

func _on_bottone_ripara_prese_pressed() -> void:
	if(ImpiantiManager.elettrico.ricercaNodo(stanzaID + "_PRESE").tensione):
		EventBus.critical_failure.emit("Nel circuito c'è ancora corrente!", "Operare sempre su circuiti non alimentati")
		return
	if (ImpiantiManager.elettrico.ricercaNodo(stanzaID + "_PRESE").condizione != NodoElettrico.Status.SANO and InventoryManager.getSelectedItem().id == "NASTRO_ISOLANTE"):
		overlay_prese.texture = nastroPreseOverlay
		bottone_ripara_prese.disabled = true
		bottone_ripara_prese.mouse_default_cursor_shape = Control.CURSOR_ARROW
		bottone_ripara_prese.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ImpiantiManager.elettrico.ricercaNodo(stanzaID + "_PRESE").condizione = NodoElettrico.Status.SANO
		EventBus.riparazione_completata.emit("ELETTRICO", stanzaID + "_PRESE")
		# cambia la texture di overlayprese con quella del riparato e cambia condizione nodo
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
		
