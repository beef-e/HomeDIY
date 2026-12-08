extends Node

var elettrico: GrafoImpianto
var idraulico: GrafoImpianto
const ID_SALVAVITA: String = "SALVAVITA" 

func _ready() -> void:
	elettrico = ElettricoBuilder.build()
	var raggiunti: Array[String] = elettrico.calcolaPropagation()

func flip_trigger(nodoID: String) -> void:
	elettrico.ricercaNodo(nodoID).toggle()
	#elettrico.calcolaPropagation()
	aggiorna_stato_elettrico()
	#EventBus.graph_state_changed.emit("Interruttore premuto")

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
