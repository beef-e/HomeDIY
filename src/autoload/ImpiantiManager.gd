extends Node

var elettrico: GrafoImpianto
var idraulico: GrafoImpianto
const ID_SALVAVITA: String = "SALVAVITA" 

func _ready() -> void:
	elettrico = ElettricoBuilder.build()
	idraulico = IdraulicoBuilder.build()
	#var raggiunti: Array[String] = elettrico.calcolaPropagation()

func flip_trigger(nodoID: String) -> void:
	elettrico.ricercaNodo(nodoID).toggle()
	aggiorna_stato_elettrico()
	verificaGuasti(elettrico.ricercaNodo(nodoID))

func aggiorna_stato_elettrico() -> void:
	elettrico.calcolaPropagation()
	# Rilevazione dispersione salvavita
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

func toggle_faucet(nodoID: String) -> void:
	verificaGuasti(idraulico.ricercaNodo(nodoID))
	idraulico.ricercaNodo(nodoID).toggle()
	aggiorna_stato_idraulico()

func aggiorna_stato_idraulico() -> void:
	idraulico.calcolaPropagation()
	
	EventBus.graph_state_changed.emit("IDRAULICO")

func montaSmonta(nodoId: String) -> void:
	var nodo := ImpiantiManager.elettrico.ricercaNodo(nodoId)
	
	if nodo.tensione and nodo.condizione != NodoElettrico.Status.SANO:
		EventBus.feedback_azione.emit("Pericolo! Stacca prima l'interruttore o la corrente.", true)
		EventBus.critical_failure.emit("Il portalampada è ancora collegato alla corrente", "Operare smepre su circuiti non alimentati")
		print("[SICUREZZA] Impossibile intervenire su ", nodo.nome, ": c'è ancora tensione!")
		return
	
	if nodo.condizione == NodoElettrico.Status.ROTTO:
		EventBus.play_sfx.emit("lampadina_svita")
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
			EventBus.feedback_azione.emit("Questa lampadina non va bene, è troppo potente. Cercane una adatta", true)
			print("[ERRATO] Questa lampadina non va bene, è troppo potente: ")
			return
		if taken != null and taken.id == "LAMPADINA_NUOVA" or (taken.id == "LAMPADINA_SPECCHIO_NUOVA" and nodo.id.contains("SPECCHIO")):
			EventBus.play_sfx.emit("lampadina_avvita")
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

func verificaGuasti(nodo: NodoImpianto) -> void:
	if nodo is NodoElettrico:
		guastoElec(nodo)
	elif nodo is NodoIdraulico:
		guastoIdr(nodo)

func guastoElec(nodo: NodoElettrico) -> void:
	if nodo.condizione != NodoElettrico.Status.SANO and not nodo.scoperto:
		scopriGuasto(nodo)
		return
	
	if not nodo.trigger:
		return
	
	for figlioID: String in elettrico.archi[nodo.id]:
		var figlio := elettrico.ricercaNodo(figlioID) as NodoElettrico
		if figlio == null:
			continue
		
		if figlio.condizione != NodoElettrico.Status.SANO and figlio.tensione and not figlio.scoperto:
			scopriGuasto(figlio)

func guastoIdr(nodo: NodoIdraulico) -> void:
	if nodo.statoGuarnizione != NodoIdraulico.Guarnizione.INTEGRA and not nodo.scoperto:
		scopriGuasto(nodo)
		return
	
	if not nodo.trigger:
		return
	
	for figlioID: String in idraulico.archi[nodo.id]:
		var figlio := idraulico.ricercaNodo(figlioID) as NodoIdraulico
		if figlio == null:
			continue
		
		if figlio.statoGuarnizione != NodoIdraulico.Guarnizione.INTEGRA and figlio.statoPressione != NodoIdraulico.Pressione.BASSA and not figlio.scoperto:
			scopriGuasto(figlio)

func scopriGuasto(nodo: NodoImpianto) -> void:
	nodo.scoperto = true
	var descrizione: String = "Guasto rilevato su: " + nodo.nome
	if (nodo is NodoElettrico):
		EventBus.guasto_scoperto.emit("ELETTRICO", nodo.id, descrizione)
	elif (nodo is NodoIdraulico):
		EventBus.guasto_scoperto.emit("IDRAULICO", nodo.id, descrizione)
