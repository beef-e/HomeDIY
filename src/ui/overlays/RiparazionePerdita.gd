extends BaseOverlay

@export_group("Texture Raccordo")
@export var tex_perdita: Texture2D
@export var tex_aperto_usurata: Texture2D
@export var tex_aperto_nuova: Texture2D
@export var tex_riparato: Texture2D

@onready var immagine_tubo: Sprite2D = $immagine_tubo

enum StatoRiparazione {
	CHIUSO_SANO,
	CHIUSO_PERDITA,
	APERTO_USURATA,
	APERTO_NUOVA,
}

var currentNode: NodoIdraulico = null
var stato: StatoRiparazione = StatoRiparazione.CHIUSO_SANO

func inizializza(dati: Dictionary) -> void:
	var nodoID: String = dati.get("nodo_id", "")
	if nodoID.is_empty():
		push_warning("RiparazionePerdita: 'nodo_id' mancante in inizializza().")
		chiudi()
		return
	
	currentNode = ImpiantiManager.idraulico.ricercaNodo(nodoID) as NodoIdraulico
	if currentNode == null:
		push_warning("RiparazionePerdita: nodo idraulico " + nodoID + " non trovato.")
		chiudi()
		return
	
	if currentNode.statoGuarnizione == NodoIdraulico.Guarnizione.PERDITA:
		stato = StatoRiparazione.CHIUSO_PERDITA
	else:
		stato = StatoRiparazione.CHIUSO_SANO
	
	assetUpdate()

func assetUpdate() -> void:
	if currentNode == null:
		return
	
	stateUpdate()
	
	match stato:
		StatoRiparazione.CHIUSO_PERDITA:
			immagine_tubo.texture = tex_perdita
		StatoRiparazione.APERTO_USURATA:
			immagine_tubo.texture = tex_aperto_usurata
		StatoRiparazione.APERTO_NUOVA:
			immagine_tubo.texture = tex_aperto_nuova
		StatoRiparazione.CHIUSO_SANO:
			immagine_tubo.texture = tex_riparato

func stateUpdate() -> void:
	if stato == StatoRiparazione.CHIUSO_SANO:
		return

	if currentNode.statoPressione != NodoIdraulico.Pressione.BASSA:
		EventBus.feedback_azione.emit("Chiudi prima la chiave dell'acqua!", true)
		pass

func buttonClick() -> void:
	if currentNode == null or stato == StatoRiparazione.CHIUSO_SANO:
		return
	
	if currentNode.statoPressione != NodoIdraulico.Pressione.BASSA:
		EventBus.feedback_azione.emit("Chiudi prima la chiave dell'acqua!", true)
		stateUpdate()
		return

	match stato:
		StatoRiparazione.CHIUSO_PERDITA:
			if InventoryManager.getSelectedItem().id != "CHIAVE_INGLESE":
				EventBus.feedback_azione.emit("Mi serve la chiave inglese", true)
				return
			stato = StatoRiparazione.APERTO_USURATA
			assetUpdate()

		StatoRiparazione.APERTO_USURATA:
			if InventoryManager.getSelectedItem().id != "CHIAVE_INGLESE":
				EventBus.feedback_azione.emit("Mi serve una guarnizione nuova", true)
				return
			stato = StatoRiparazione.APERTO_NUOVA
			assetUpdate()

		StatoRiparazione.APERTO_NUOVA:
			if InventoryManager.getSelectedItem().id != "CHIAVE_INGLESE":
				EventBus.feedback_azione.emit("Devo chiudere tutto con la chiave inglese", true)
				return
			fullfillDamage()

func fullfillDamage() -> void:
	currentNode.statoGuarnizione = NodoIdraulico.Guarnizione.INTEGRA
	ImpiantiManager.aggiorna_stato_idraulico()
	EventBus.riparazione_completata.emit("IDRAULICO", currentNode.id)
	EventBus.feedback_azione.emit(currentNode.nome + " riparato! Ora puoi riaprire la chiave.", false)
	stato = StatoRiparazione.CHIUSO_SANO
	assetUpdate()

func _on_button_chiudi_pressed() -> void:
	chiudi()

func _on_button_main_pressed() -> void:
	buttonClick()
