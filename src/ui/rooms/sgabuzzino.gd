extends Node2D

@onready var sfondo_light: Sprite2D = $sfondo_light
@onready var sfondo_dark: Sprite2D = $sfondo_dark
@export var scena_quadro_elettrico: PackedScene
@export var scatolaDerivazioneScene: PackedScene
@export var textureDerivazioneOpen: Texture2D
@export var scenaContenitore: PackedScene
@export var textureLuciDerivazone: Texture2D
@export var texturePreseDerivazone: Texture2D
@export var textureNastroLuci: Texture2D
@export var textureNastroPrese: Texture2D

func _ready() -> void:
	EventBus.graph_state_changed.connect(_grafo_aggiornato)
	update_elec()
	update_idra()

func _grafo_aggiornato(impiantoID: String) -> void:
	if(impiantoID == "ELETTRICO"):
		# devo aggiornare le luci e tutti i componenti elettrici
		update_elec()
	elif(impiantoID == "IDRAULICO"):
		update_idra()

func update_elec() -> void:
	var lampa := ImpiantiManager.elettrico.ricercaNodo("LAMP_SGABUZZINO")
	if (lampa.is_working()):
		sfondo_dark.visible = false
		sfondo_light.visible = true
	else:
		sfondo_dark.visible = true
		sfondo_light.visible = false

func update_idra() -> void:
	pass

func _on_interruttore_sgabuzzino_pressed() -> void:
	ImpiantiManager.flip_trigger("INT_SGABUZZINO")
	EventBus.interactable_clicked.emit("interruttore_sgabuzzino")

func _on_lampadine_nuove_pressed() -> void:
	var ricambio := Item.new("LAMPADINA_NUOVA", "Lampadina LED", Item.Categoria.NUOVO)
	InventoryManager.aggiungiItem(ricambio)


func _on_bottone_lampadina_pressed() -> void:
	ImpiantiManager.montaSmonta("LAMP_SGABUZZINO")


func _on_bottone_salvavita_pressed() -> void:
	OverlayManager.apriOverlay(scena_quadro_elettrico)


func _on_bottone_derivazione_pressed() -> void:
	OverlayManager.apriOverlay(scatolaDerivazioneScene, {
		"stanza_id": "SGABUZZINO",
		"texture_aperta": textureDerivazioneOpen,
		"texture_luci": textureLuciDerivazone,
		"texture_prese": texturePreseDerivazone,
		"texture_nastro_prese": textureNastroPrese,
		"texture_nastro_luci": textureNastroLuci
	})


func _on_bottone_attrezzi_pressed() -> void:
	EventBus.play_sfx.emit("cassetta_apri")
	OverlayManager.apriOverlay(scenaContenitore, {
		"contenitore_id": "cassetta_attrezzi",
		"titolo": "Cassetta degli Attrezzi"
	})


func _on_bottone_cassettiera_pressed() -> void:
	EventBus.play_sfx.emit("cassettiera_apri")
	OverlayManager.apriOverlay(scenaContenitore, {
		"contenitore_id": "cassettiera",
		"titolo": "Cassettiera Ricambi"
	})


func _on_chiave_acqua_pressed() -> void:
	ImpiantiManager.toggle_faucet("CHIAVE_GENERALE")
	if (ImpiantiManager.idraulico.ricercaNodo("CHIAVE_GENERALE").trigger == false):
		EventBus.feedback_azione.emit("La chiave dell'acqua è chiusa", false)
	else:
		EventBus.feedback_azione.emit("La chiave dell'acqua è aperta", false)
	EventBus.interactable_clicked.emit("CHIAVE_GENERALE")


func _on_bottone_spazzatura_pressed() -> void:
	if (InventoryManager.getSelectedItem() != null):
		if(InventoryManager.getSelectedItem().tipo == Item.Categoria.ATTREZZO):
			EventBus.feedback_azione.emit("Riponi gli attrezzi al loro posto", true)
			return
		InventoryManager.consumaItem()
