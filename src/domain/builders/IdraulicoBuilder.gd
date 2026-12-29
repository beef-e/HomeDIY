class_name IdraulicoBuilder
extends RefCounted

static func build() -> GrafoImpianto:
	var grafo := GrafoImpianto.new("IDRAULICO")
	
	# --- AGGIUNGERE I PESI ---

	# --- Radice (SORGENTE) ---
	var chiave_generale := NodoIdraulico.new("CHIAVE_GENERALE", "Chiave generale", NodoImpianto.TipoNodo.SORGENTE)
	grafo.aggiungiNodo(chiave_generale, true)

	# --- Valvole di controllo stanza ---
	var chiave_bagno := NodoIdraulico.new("CHIAVE_BAGNO", "Chiave bagno", NodoImpianto.TipoNodo.CONTROLLO)
	var chiave_cucina := NodoIdraulico.new("CHIAVE_CUCINA", "Chiave cucina", NodoImpianto.TipoNodo.CONTROLLO)

	# --- Terminali Bagno ---
	var scaldabagno := NodoIdraulico.new("SCALDABAGNO", "Scaldabagno", NodoImpianto.TipoNodo.TERMINALE) # Peso calcolato 0.6 rimosso per inaccessibilità - probPerdita 0.8
	var lavabo := NodoIdraulico.new("LAVABO", "Lavabo", NodoImpianto.TipoNodo.TERMINALE, 1.5, 0.4) 
	var vasca := NodoIdraulico.new("VASCA", "Vasca", NodoImpianto.TipoNodo.TERMINALE, 0.9, 0.4)
	var wc := NodoIdraulico.new("WC", "WC", NodoImpianto.TipoNodo.TERMINALE, 2.0, 1.0)  # Peso da confermare
	var bidet := NodoIdraulico.new("BIDET", "Bidet", NodoImpianto.TipoNodo.TERMINALE, 0.6, 0.6)
	var lavatrice := NodoIdraulico.new("LAVATRICE", "Lavatrice", NodoImpianto.TipoNodo.TERMINALE) # Peso calcolato 1.2 rimosso per inaccessibilità - probPerdita 0.8

	# --- Terminale Cucina ---
	var lavello := NodoIdraulico.new("LAVELLO", "Lavello", NodoImpianto.TipoNodo.TERMINALE, 2.0, 0.3)

	# --- Scarico (nodo convergente finale) ---
	var scarico := NodoIdraulico.new("SCARICO", "Scarico", NodoImpianto.TipoNodo.TERMINALE) # Peso calcolato 1.2 rimosso per inaccessibilità

	# Inserimento nodi nel grafo usando foreach
	for nodo: NodoIdraulico in [
		chiave_bagno, chiave_cucina,
		scaldabagno, lavabo, vasca, wc, bidet, lavatrice,
		lavello,
		scarico
	]:
		grafo.aggiungiNodo(nodo)

	# Connessioni
	grafo.aggiungiArco(chiave_generale.id, chiave_bagno.id)
	grafo.aggiungiArco(chiave_generale.id, chiave_cucina.id)
	
	grafo.aggiungiArco(chiave_bagno.id, scaldabagno.id)
	grafo.aggiungiArco(chiave_bagno.id, lavabo.id)
	grafo.aggiungiArco(chiave_bagno.id, vasca.id)
	grafo.aggiungiArco(chiave_bagno.id, wc.id)
	grafo.aggiungiArco(chiave_bagno.id, bidet.id)
	grafo.aggiungiArco(chiave_bagno.id, lavatrice.id)
	
	grafo.aggiungiArco(chiave_cucina.id, lavello.id)

	# Connessioni verso Scarico
	grafo.aggiungiArco(lavabo.id, scarico.id)
	grafo.aggiungiArco(vasca.id, scarico.id)
	grafo.aggiungiArco(wc.id, scarico.id)
	grafo.aggiungiArco(bidet.id, scarico.id)
	grafo.aggiungiArco(lavatrice.id, scarico.id)
	grafo.aggiungiArco(lavello.id, scarico.id)

	return grafo
