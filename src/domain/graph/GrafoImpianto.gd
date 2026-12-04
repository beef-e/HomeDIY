class_name GrafoImpianto
extends RefCounted

var nomeImpianto: String
var idSorgente: String = ""
var nodi = {}
var archi = {}

func _init(p_nome: String) -> void:
	nomeImpianto=p_nome

func aggiungiNodo(p_nodo: NodoImpianto, p_is_sorgente: bool = false) -> void:
	nodi[p_nodo.id] = p_nodo
	archi[p_nodo.id] = []
	if (p_is_sorgente):
		idSorgente = p_nodo.id

#TODO: funzione per propagazione
func aggiungiArco(idStart: String, idDest: String) -> void:
	if nodi.has(idStart) and nodi.has(idDest):
		if (not archi[idStart].has(idDest)):
			archi[idStart].append(idDest)

func ricercaNodo(nodeID: String) -> NodoImpianto:
	return nodi.get(nodeID, null)

func calcolaPropagation() -> void:
	pass
