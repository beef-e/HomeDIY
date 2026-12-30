class_name GrafoImpianto
extends RefCounted

var nomeImpianto: String
var idSorgente: String = ""
var nodi = {}
var archi = {}
var predecessori = {}

func _init(p_nome: String) -> void:
	nomeImpianto=p_nome

func aggiungiNodo(p_nodo: NodoImpianto, p_is_sorgente: bool = false) -> void:
	nodi[p_nodo.id] = p_nodo
	archi[p_nodo.id] = []
	if (p_is_sorgente):
		idSorgente = p_nodo.id

func aggiungiArco(idStart: String, idDest: String) -> void:
	if nodi.has(idStart) and nodi.has(idDest):
		if (not archi[idStart].has(idDest)):
			archi[idStart].append(idDest)

func ricercaNodo(nodeID: String) -> NodoImpianto:
	return nodi.get(nodeID, null)

func calcolaPropagation() -> Array[String]:
	var raggiunti: Array[String] = []
	predecessori.clear()

	# 1) Reset: a ogni chiamata si ricalcola tutto da zero
	for id: String in nodi:
		_resetNodo(nodi[id])

	# 2) In coda la sorgente (o le sorgenti)
	var coda: Array[String] = []
	var testa: int = 0
	for id_sorgente: String in _trovaSorgenti():
		predecessori[id_sorgente] = ""
		coda.append(id_sorgente)

	# 3) Visita BFS
	while testa < coda.size():
		var id_corrente: String = coda[testa]
		testa += 1
		var nodo: NodoImpianto = nodi[id_corrente]
		raggiunti.append(id_corrente)
		_nodoRaggiunto(nodo, predecessori[id_corrente])

		if not _lasciaPassare(nodo):
			continue # il nodo è raggiunto/alimentato, ma il flusso si ferma qui

		for id_vicino: String in archi.get(id_corrente, []):
			if id_vicino.is_empty() or predecessori.has(id_vicino) or not nodi.has(id_vicino):
				continue
			predecessori[id_vicino] = id_corrente
			coda.append(id_vicino)
	return raggiunti

func percorsoDaSorgente(nodeID: String) -> Array[String]:
	var percorso: Array[String] = []
	if nodeID.is_empty() or not predecessori.has(nodeID):
		return percorso
	var corrente: String = nodeID
	while corrente != "":
		percorso.push_front(corrente)
		corrente = predecessori[corrente]
	return percorso

func _trovaSorgenti() -> Array[String]:
	var sorgenti: Array[String] = []
	if not idSorgente.is_empty() and nodi.has(idSorgente):
		sorgenti.append(idSorgente)
	for id: String in nodi:
		if id.is_empty() or id == idSorgente:
			continue
		if (nodi[id] as NodoImpianto).tipo == NodoImpianto.TipoNodo.SORGENTE:
			sorgenti.append(id)
	return sorgenti

func _resetNodo(nodo: NodoImpianto) -> void:
	nodo.reset()

func _nodoRaggiunto(nodo: NodoImpianto, id_precedente: String) -> void:
	nodo.attiva(nodo, id_precedente)

func _lasciaPassare(nodo: NodoImpianto) -> bool:
	if nodo.tipo == NodoImpianto.TipoNodo.CONTROLLO or nodo.tipo == NodoImpianto.TipoNodo.SORGENTE:
		return nodo.is_working()
	return true

func get_tutti_gli_id() -> Array[String]:
	var ids: Array[String] = []
	ids.assign(nodi.keys())
	return ids
