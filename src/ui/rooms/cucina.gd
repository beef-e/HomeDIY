extends Node2D

@onready var sfondo_dark: Sprite2D = $sfondo_dark
@onready var sfondo_light: Sprite2D = $sfondo_light
@onready var burners_overlay: Sprite2D = $Burners_overlay
@onready var rubinetto_overlay: Sprite2D = $Rubinetto_overlay
@onready var oven_overlay: Sprite2D = $Oven_overlay
@export var scatolaDerivazioneScene: PackedScene
@export var textureLavello: PackedScene
@export var RiparazionePerdita: PackedScene
@export var textureDerivazioneOpen: Texture2D
@export var textureLuciDerivazone: Texture2D
@export var texturePreseDerivazone: Texture2D
@export var textureNastroLuci: Texture2D
@export var textureNastroPrese: Texture2D

func _ready() -> void:
	EventBus.graph_state_changed.connect(_grafo_aggiornato)
	update_elec()
	update_idra()
	if (AudioManager.showKitchenBurners):
		burners_overlay.visible = true
		EventBus.play_sfx.emit("piano_running")

func _exit_tree() -> void:
	EventBus.stop_sfx.emit("acqua_off")
	EventBus.stop_sfx.emit("piano_on")

func _grafo_aggiornato(impiantoID: String) -> void:
	if(impiantoID == "ELETTRICO"):
		# devo aggiornare le luci e tutti i componenti elettrici
		update_elec()
	elif(impiantoID == "IDRAULICO"):
		update_idra()

func update_elec() -> void:
	var lampa1 := ImpiantiManager.elettrico.ricercaNodo("LAMP_CUCINA")
	var forno := ImpiantiManager.elettrico.ricercaNodo("FORNO")
	
	if (lampa1.is_working()):
		sfondo_dark.visible = false
		sfondo_light.visible = true
	else:
		sfondo_dark.visible = true
		sfondo_light.visible = false
		
		
	if (forno.is_working()):
		oven_overlay.visible = true
	else:
		oven_overlay.visible = false

func update_idra() -> void:
	# Verifica tutti gli utilizzatori idraulici della stanza
	var lavabo := ImpiantiManager.idraulico.ricercaNodo("LAVELLO")
	
	# Apre e chiude i rubinetti (lavello)
	if (lavabo.is_working()):
		EventBus.play_sfx.emit("acqua_on")
		rubinetto_overlay.visible = true
	else:
		EventBus.stop_sfx.emit("acqua_off")
		rubinetto_overlay.visible = false


func _on_interruttore_luce_pressed() -> void:
	ImpiantiManager.flip_trigger("INT_CUCINA")
	EventBus.interactable_clicked.emit("interruttore_cucina")

func _on_interruttore_burners_pressed() -> void:
	burners_overlay.visible= not burners_overlay.visible
	if (burners_overlay.visible):
		EventBus.play_sfx.emit("piano_on")
		AudioManager.showKitchenBurners = true
	else :
		EventBus.stop_sfx.emit("piano_off")
		AudioManager.showKitchenBurners = false
	EventBus.interactable_clicked.emit("interruttore_fornelli")


func _on_interruttore_faucet_pressed() -> void:
	ImpiantiManager.toggle_faucet("LAVELLO")
	EventBus.interactable_clicked.emit("LAVELLO")


func _on_interruttore_oven_pressed() -> void:
	ImpiantiManager.flip_trigger("FORNO")
	EventBus.play_sfx.emit("ON")
	EventBus.interactable_clicked.emit("interruttore_forno")


func _on_bottone_lampadina_pressed() -> void:
	ImpiantiManager.montaSmonta("LAMP_CUCINA")


func _on_bottone_derivazione_pressed() -> void:
	OverlayManager.apriOverlay(scatolaDerivazioneScene, {
		"stanza_id": "CUCINA",
		"texture_aperta": textureDerivazioneOpen,
		"texture_luci": textureLuciDerivazone,
		"texture_prese": texturePreseDerivazone,
		"texture_nastro_prese": textureNastroPrese,
		"texture_nastro_luci": textureNastroLuci
	})

func _on_bottone_lavello_pressed() -> void:
	selezionaGuastoIdraulico("LAVELLO", textureLavello)

func selezionaGuastoIdraulico(nodoID: String, texture: PackedScene = null) -> void:
	var nodo := ImpiantiManager.idraulico.ricercaNodo(nodoID)
	if (nodo != null and nodo.statoGuarnizione == NodoIdraulico.Guarnizione.PERDITA):
		OverlayManager.apriOverlay(RiparazionePerdita, {"nodo_id": nodoID})
	else:
		OverlayManager.apriOverlay(texture, {"nodo_id": nodoID})
