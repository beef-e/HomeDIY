extends Node2D

@onready var sfondo_light: Sprite2D = $sfondo_light
@onready var sfondo_dark: Sprite2D = $sfondo_dark
@export var scena_quadro_elettrico: PackedScene
@export var scatolaDerivazioneScene: PackedScene
@export var textureDerivazioneOpen: Texture2D
@export var scenaContenitore: PackedScene

func _ready() -> void:
	EventBus.graph_state_changed.connect(_grafo_aggiornato)
	update_elec()

func _grafo_aggiornato(impiantoID: String) -> void:
	if(impiantoID == "ELETTRICO"):
		# devo aggiornare le luci e tutti i componenti elettrici
		update_elec()

func update_elec() -> void:
	var lampa := ImpiantiManager.elettrico.ricercaNodo("LAMP_SGABUZZINO")
	if (lampa.is_working()):
		sfondo_dark.visible = false
		sfondo_light.visible = true
	else:
		sfondo_dark.visible = true
		sfondo_light.visible = false

func _on_interruttore_sgabuzzino_pressed() -> void:
	ImpiantiManager.flip_trigger("INT_SGABUZZINO")
	EventBus.interactable_clicked.emit("interruttore_sgabuzzino")

func _on_lampadine_nuove_pressed() -> void:
	var ricambio := Item.new("LAMPADINA_NUOVA", "Lampadina LED", Item.Categoria.NUOVO)
	InventoryManager.aggiungiItem(ricambio)
	######## # momentaneo ########
	# ImpiantiManager.elettrico.ricercaNodo("LAMP_SGABUZZINO").condizione = NodoElettrico.Status.ROTTO
	# ImpiantiManager.aggiorna_stato_elettrico()


func _on_bottone_lampadina_pressed() -> void:
	ImpiantiManager.montaSmonta("LAMP_SGABUZZINO")


func _on_bottone_salvavita_pressed() -> void:
	OverlayManager.apriOverlay(scena_quadro_elettrico)


func _on_bottone_derivazione_pressed() -> void:
	OverlayManager.apriOverlay(scatolaDerivazioneScene, {
		"nodo_id": "",
		"texture_aperta": textureDerivazioneOpen,
		"pos_guasto": ""
	})


func _on_bottone_attrezzi_pressed() -> void:
	OverlayManager.apriOverlay(scenaContenitore, {
		"contenitore_id": "cassetta_attrezzi",
		"titolo": "Cassetta degli Attrezzi"
	})


func _on_bottone_cassettiera_pressed() -> void:
	OverlayManager.apriOverlay(scenaContenitore, {
		"contenitore_id": "cassettiera",
		"titolo": "Cassettiera Ricambi"
	})
