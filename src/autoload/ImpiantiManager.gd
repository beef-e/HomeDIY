extends Node

var elettrico: GrafoImpianto
var idraulico: GrafoImpianto

func _ready() -> void:
	elettrico = ElettricoBuilder.build()
	var raggiunti: Array[String] = elettrico.calcolaPropagation()

func flip_trigger(nodoID: String) -> void:
	elettrico.ricercaNodo(nodoID).toggle()
	elettrico.calcolaPropagation()
	EventBus.graph_state_changed.emit("Interruttore premuto")
