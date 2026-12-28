extends BaseOverlay

@onready var interruttore_1: Sprite2D = $PanelContainer/interruttore_1
@onready var interruttore_2: Sprite2D = $PanelContainer/interruttore_2
@onready var interruttore_3: Sprite2D = $PanelContainer/interruttore_3

func _ready() -> void:
	EventBus.graph_state_changed.connect(_grafo_aggiornato)
	update_elec()

func _grafo_aggiornato(impiantoID: String) -> void:
	if(impiantoID == "ELETTRICO"):
		# devo aggiornare le luci e tutti i componenti elettrici
		update_elec()

func update_elec() -> void:
	var salva = ImpiantiManager.elettrico.ricercaNodo("SALVAVITA")
	var luci = ImpiantiManager.elettrico.ricercaNodo("MAGN_LUCI")
	var prese = ImpiantiManager.elettrico.ricercaNodo("MAGN_PRESE")
	
	if (salva.is_on()):
		interruttore_1.visible = false
	else:
		interruttore_1.visible = true

	if (prese.is_on()):
		interruttore_2.visible = false
	else:
		interruttore_2.visible = true
	
	if (luci.is_on()):
		interruttore_3.visible = false
	else:
		interruttore_3.visible = true

func _on_button_chiudi_pressed() -> void:
	chiudi()

func _on_button_interruttore_1_pressed() -> void:
	EventBus.play_sfx.emit("salvavita")
	ImpiantiManager.flip_trigger("SALVAVITA")

func _on_button_interruttore_2_pressed() -> void:
	EventBus.play_sfx.emit("salvavita")
	ImpiantiManager.flip_trigger("MAGN_PRESE")

func _on_button_interruttore_3_pressed() -> void:
	EventBus.play_sfx.emit("salvavita")
	ImpiantiManager.flip_trigger("MAGN_LUCI")
