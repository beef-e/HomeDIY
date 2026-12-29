extends Node2D

@onready var sfondo_light: Sprite2D = $sfondo_light
@onready var sfondo_dark: Sprite2D = $sfondo_dark
@onready var rubinetto_1: Sprite2D = $rubinetto1
@onready var rubinetto_1_dark: Sprite2D = $rubinetto1_dark
@onready var rubinetto_2: Sprite2D = $rubinetto2
@onready var rubinetto_2_dark: Sprite2D = $rubinetto2_dark
@onready var rubinetto_3: Sprite2D = $rubinetto3
@onready var rubinetto_3_dark: Sprite2D = $rubinetto3_dark
@onready var wc_light: Sprite2D = $WC_light
@onready var wc_dark: Sprite2D = $WC_dark
@onready var specchio: Sprite2D = $specchio
@onready var specchio_spento: Sprite2D = $specchio_spento
@onready var lavatrice: Sprite2D = $lavatrice
@export var scatolaDerivazioneScene: PackedScene
@export var textureLavabo: PackedScene
@export var textureVasca: PackedScene
@export var textureBidet: PackedScene
@export var RiparazionePerdita: PackedScene
@export var textureDerivazioneOpen: Texture2D
@export var textureLuciDerivazone: Texture2D
@export var texturePreseDerivazone: Texture2D
@export var textureNastroLuci: Texture2D
@export var textureNastroPrese: Texture2D

var acquaAperta: bool

func _ready() -> void:
	EventBus.graph_state_changed.connect(_grafo_aggiornato)
	update_elec()
	acquaAperta = false
	update_idra()

func _exit_tree() -> void:
	EventBus.stop_sfx.emit("acqua_off")


func _grafo_aggiornato(impiantoID: String) -> void:
	if(impiantoID == "ELETTRICO"):
		# devo aggiornare le luci e tutti i componenti elettrici
		update_elec()
	elif(impiantoID == "IDRAULICO"):
		update_idra()

func update_elec() -> void:
	# Verifica tutti gli utilizzatori elettrici della stanza
		var lampa1 := ImpiantiManager.elettrico.ricercaNodo("LAMP_BAGNO")
		var lampa2 := ImpiantiManager.elettrico.ricercaNodo("LAMP_SPECCHIO")
		var washer := ImpiantiManager.elettrico.ricercaNodo("LAVATRICE")
		
			# Spegne o accende lampadine
		if (lampa1.is_working()):
			sfondo_dark.visible = false
			sfondo_light.visible = true
		else:
			sfondo_dark.visible = true
			sfondo_light.visible = false
		
		if(lampa2.is_working()):
			specchio.visible = true
			specchio_spento.visible = false
		else:
			specchio.visible = false
			specchio_spento.visible = true
			
			# Spegne o accende lavatrice
		if(ImpiantiManager.elettrico.ricercaNodo("LAVATRICE").is_working()):
			lavatrice.visible = true
		else:
			lavatrice.visible = false
		check_luci_specchio()
		check_tazza_wc()

func update_idra() -> void:
	# Verifica tutti gli utilizzatori idraulici della stanza
	var lavabo := ImpiantiManager.idraulico.ricercaNodo("LAVABO")
	var bidet := ImpiantiManager.idraulico.ricercaNodo("BIDET")
	#var WC := ImpiantiManager.idraulico.ricercaNodo("WC")
	var vasca := ImpiantiManager.idraulico.ricercaNodo("VASCA")
	#var washer := ImpiantiManager.idraulico.ricercaNodo("LAVATRICE")
	
	# Apre e chiude i rubinetti (vasca, bidet, lavabo)
	if (lavabo.is_working()):
		EventBus.play_sfx.emit("acqua_on")
		rubinetto_1.visible = true
		acquaAperta = true
	else:
		rubinetto_1.visible = false
	
	if(vasca.is_working()):
		EventBus.play_sfx.emit("acqua_on")
		rubinetto_2.visible = true
		acquaAperta = true
	else:
		rubinetto_2.visible = false
	
	if (bidet.is_working()):
		EventBus.play_sfx.emit("acqua_on")
		rubinetto_3.visible = true
		acquaAperta = true
	else:
		rubinetto_3.visible = false
	
	if acquaAperta == false:
		EventBus.stop_sfx.emit("acqua_off")

func _on_interruttore_luce_pressed() -> void:
	ImpiantiManager.flip_trigger("INT_BAGNO")
	EventBus.interactable_clicked.emit("interruttore_bagno")


func _on_interruttore_specchio_pressed() -> void:
	ImpiantiManager.flip_trigger("INT_BAGNO_SPECCHIO")
	EventBus.interactable_clicked.emit("interruttore_specchio")


func _on_interruttore_specchio_2_pressed() -> void:
	ImpiantiManager.montaSmonta("LAMP_SPECCHIO")


func _on_interruttore_lavatrice_pressed() -> void:
	EventBus.play_sfx.emit("lavatrice_bip")
	ImpiantiManager.flip_trigger("LAVATRICE")
	EventBus.interactable_clicked.emit("lavatrice")


func check_luci_specchio() -> void:
	if(sfondo_dark.visible):
		specchio_spento.visible = false
	if (sfondo_light.visible and !specchio.visible):
		specchio_spento.visible = true

func check_tazza_wc() -> void:
	if(sfondo_dark.visible and wc_light.visible):
		wc_light.visible = false
		wc_dark.visible = true
		pass
	if((sfondo_light.visible or specchio.visible) and wc_dark.visible):
		wc_dark.visible = false
		wc_light.visible = true


func _on_interruttore_rubinetto_1_pressed() -> void:
	acquaAperta = false
	ImpiantiManager.toggle_faucet("LAVABO")
	EventBus.interactable_clicked.emit("LAVABO")

func _on_interruttore_rubinetto_2_pressed() -> void:
	acquaAperta = false
	ImpiantiManager.toggle_faucet("VASCA")
	EventBus.interactable_clicked.emit("VASCA")

func _on_interruttore_rubinetto_3_pressed() -> void:
	acquaAperta = false
	ImpiantiManager.toggle_faucet("BIDET")
	EventBus.interactable_clicked.emit("BIDET")


func _on_interruttore_wc_pressed() -> void:
	if (sfondo_light.visible):
		wc_light.visible = not wc_light.visible
	else:
			wc_dark.visible = not wc_dark.visible


func _on_bottone_lampadina_pressed() -> void:
	ImpiantiManager.montaSmonta("LAMP_BAGNO")


func _on_bottone_derivazione_pressed() -> void:
	OverlayManager.apriOverlay(scatolaDerivazioneScene, {
		"stanza_id": "BAGNO",
		"texture_aperta": textureDerivazioneOpen,
		"texture_luci": textureLuciDerivazone,
		"texture_prese": texturePreseDerivazone,
		"texture_nastro_prese": textureNastroPrese,
		"texture_nastro_luci": textureNastroLuci
	})


func _on_bottone_dettaglio_lavabo_pressed() -> void:
	selezionaGuastoIdraulico("LAVABO", textureLavabo)
	return


func _on_bottone_dettaglio_vasca_pressed() -> void:
	selezionaGuastoIdraulico("VASCA", textureVasca)
	return


func _on_bottone_dettaglio_bidet_pressed() -> void:
	selezionaGuastoIdraulico("BIDET", textureBidet)
	return


func _on_bottone_dettaglio_wc_pressed() -> void:
	OverlayManager.apriOverlay(RiparazionePerdita, {"nodo_id": "WC"})


func _on_bottone_dettaglio_lavatrice_pressed() -> void:
	OverlayManager.apriOverlay(RiparazionePerdita, {"nodo_id": "LAVATRICE"})

func selezionaGuastoIdraulico(nodoID: String, texture: PackedScene = null) -> void:
	var nodo := ImpiantiManager.idraulico.ricercaNodo(nodoID)
	if (nodo != null and nodo.statoGuarnizione == NodoIdraulico.Guarnizione.PERDITA):
		OverlayManager.apriOverlay(RiparazionePerdita, {"nodo_id": nodoID})
	else:
		OverlayManager.apriOverlay(texture, {"nodo_id": nodoID})
