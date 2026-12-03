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

#TODO: funzione per aggiungere archi (collegamenti), ricerca nodo, propagazione
