extends BaseOverlay

@export var confs: Array[AssetSanitario] = []

@onready var sanitario_texture: Sprite2D = $sanitario
@onready var button_info: Button = $button_info

const MIN_STURATE: int = 6
const MAX_STURATE: int = 10

var currentAsset: AssetSanitario = null
var currentNode: NodoIdraulico = null
var currentState: String = "VUOTO"

var sturateFatte: int = 0
var sturateNum: int = 0

func inizializza(dati: Dictionary) -> void:
	var nodoID: String = dati.get("nodo_id", "")
	if nodoID.is_empty():
		push_warning("RiparazioneSanitario: 'nodo_id' mancante in inizializza().")
		chiudi()
		return
	
	currentAsset = trovaAsset(nodoID)
	if currentAsset == null:
		push_warning("RiparazioneSanitario: nessun AssetSanitario trovato per " + nodoID)
		chiudi()
		return
	
	currentNode = ImpiantiManager.idraulico.ricercaNodo(nodoID) as NodoIdraulico
	if currentNode == null:
		push_warning("RiparazioneSanitario: nodo idraulico " + nodoID + "non trovato.")
		chiudi()
		return
	
	sturateFatte = 0
	sturateNum = 0
	
	if currentNode.statoGuarnizione == NodoIdraulico.Guarnizione.OTTURATO:
		currentState = "OTTURATO"
	else:
		currentState = "VUOTO"
	
	
	assetUpdate()

func trovaAsset(nodoID: String) -> AssetSanitario:
	for asset: AssetSanitario in confs:
		if asset != null and asset.nodoID == nodoID:
			return asset
	return null

func assetUpdate() -> void:
	if currentAsset == null or currentNode == null:
		return
	
	sanitario_texture.texture = currentAsset.getTexture(currentState)


func _on_button_chiudi_pressed() -> void:
	chiudi()


func _on_button_info_pressed() -> void:
	if currentNode == null or currentState != "OTTURATO":
		if(currentState == "UP"):
			EventBus.feedback_azione.emit("Usa le frecce ↑ e ↓ per sturare il lavandino", true)
		return
	
	if (InventoryManager.getSelectedItem() == null or InventoryManager.getSelectedItem().id != "STURALAVANDINI"):
		EventBus.feedback_azione.emit("Mi serve lo sturalavandini", true)
		return
	
	sturateFatte = 0
	sturateNum = randi_range(MIN_STURATE, MAX_STURATE)
	currentState = "UP"
	assetUpdate()

func _unhandled_input(event: InputEvent) -> void:
	if get_tree().paused:
		return
	if currentState != "UP" and currentState != "DOWN":
		return
	if not OverlayManager.isCurrent(self):
		return
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	
	var key_event := event as InputEventKey
	
	if currentState == "UP" and key_event.keycode == KEY_DOWN :
		EventBus.play_sfx.emit("stura_giù")
		sturataUpdate("DOWN")
		get_viewport().set_input_as_handled()
	elif currentState == "DOWN" and key_event.keycode == KEY_UP:
		EventBus.play_sfx.emit("stura_su")
		sturataUpdate("UP")
		get_viewport().set_input_as_handled()

func sturataUpdate(nextStato: String) -> void:
	sturateFatte += 1
	if sturateFatte >= sturateNum:
		EventBus.play_sfx.emit("water_falling")
		fullfillDamage()
		return
	currentState = nextStato
	assetUpdate()

func fullfillDamage() -> void:
	currentNode.statoGuarnizione = NodoIdraulico.Guarnizione.INTEGRA
	ImpiantiManager.aggiorna_stato_idraulico() 
	EventBus.riparazione_completata.emit("IDRAULICO", currentNode.id)
	EventBus.feedback_azione.emit(currentAsset.nodoID + " sturato!", false)
	
	currentState = "VUOTO"
	sturateFatte = 0
	sturateNum = 0
	assetUpdate()
