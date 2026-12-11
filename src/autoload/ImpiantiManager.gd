extends Node

var elettrico: GrafoImpianto
var idraulico: GrafoImpianto
const ID_SALVAVITA: String = "SALVAVITA" 

func _ready() -> void:
	elettrico = ElettricoBuilder.build()
	var raggiunti: Array[String] = elettrico.calcolaPropagation()

func flip_trigger(nodoID: String) -> void:
	elettrico.ricercaNodo(nodoID).toggle()
	aggiorna_stato_elettrico()

func aggiorna_stato_elettrico() -> void:
	elettrico.calcolaPropagation()
	var dispersione_rilevata: bool = false
	for id: String in elettrico.nodi:
		var nodo = elettrico.nodi[id] as NodoElettrico
		if (nodo != null and nodo.tensione and nodo.condizione == NodoElettrico.Status.NON_ISOLATO):
			dispersione_rilevata = true
			break
	if dispersione_rilevata:
		var salvavita := elettrico.ricercaNodo(ID_SALVAVITA) as NodoElettrico
		if salvavita != null and salvavita.trigger:
			salvavita.trigger = false
			elettrico.calcolaPropagation()
	EventBus.graph_state_changed.emit("ELETTRICO")

func montaSmonta(nodoId: String) -> void:
	var nodo := ImpiantiManager.elettrico.ricercaNodo(nodoId)
	
	if nodo.tensione and nodo.condizione != NodoElettrico.Status.SANO:
		EventBus.feedback_azione.emit("Pericolo! Stacca prima l'interruttore o la corrente.", true)
		EventBus.critical_failure.emit("Il portalampada è ancora collegato alla corrente", "Operare smepre su circuiti non alimentati")
		print("[SICUREZZA] Impossibile intervenire su ", nodo.nome, ": c'è ancora tensione!")
		return
	
	if nodo.condizione == NodoElettrico.Status.ROTTO:
		var scarto := Item.new("LAMPADINA_ROTTA", "Lampadina rotta", Item.Categoria.USATO)
		if(nodo.id.contains("SPECCHIO")):
			scarto.id = "LAMPADINA_SPECCHIO_ROTTA"
			scarto.nome = "Lampadina specchio rotta"
		if (InventoryManager.aggiungiItem(scarto)):
			nodo.condizione = NodoElettrico.Status.ASSENTE
			aggiorna_stato_elettrico()
			EventBus.feedback_azione.emit("Lampadina fulminata smontata.", false)
			print("[RIPARAZIONE] Smontata: ", nodo.nome)
		return
	
	if nodo.condizione == NodoElettrico.Status.ASSENTE:
		var taken = InventoryManager.getSelectedItem()
		if (nodo.id.contains("SPECCHIO") and taken != null and taken.id == "LAMPADINA_NUOVA"):
			# EventBus.feedback_azione.emit("Lampadina fulminata smontata.", false)
			print("[ERRATO] Questa lampadina non va bene, è troppo potente: ")
			return
		if taken != null and taken.id == "LAMPADINA_NUOVA":
			InventoryManager.consumaItem()
			nodo.condizione = NodoElettrico.Status.SANO
			nodo.scoperto = false
			aggiorna_stato_elettrico()
			EventBus.riparazione_completata.emit("ELETTRICO", nodo.id)
			EventBus.feedback_azione.emit("Nuova lampadina montata!", false)
			print("[RIPARAZIONE] Completata su: ", nodo.nome)
		else:
			EventBus.feedback_azione.emit("Seleziona una lampadina nuova dall'inventario.", true)
			print("[RIPARAZIONE] Portalampada vuoto: serve LAMPADINA_NUOVA selezionata.")
