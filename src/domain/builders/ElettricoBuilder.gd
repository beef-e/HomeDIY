class_name ElettricoBuilder
extends Node

static func build() -> GrafoImpianto: 
	var grafo: GrafoImpianto = GrafoImpianto.new("elettrico")
	
	var sorgente: NodoElettrico = NodoElettrico.new("ELEC_CONTATORE", "Contatore", 3000, NodoImpianto.TipoNodo.SORGENTE)
	grafo.aggiungiNodo(sorgente, true)
	
	# Creazione nodi controllo principali
	var nodo := NodoElettrico.new("SALVAVITA", "Salvavita", 0, NodoImpianto.TipoNodo.CONTROLLO)
	grafo.aggiungiNodo(nodo)
	
	nodo = NodoElettrico.new("MAGN_LUCI", "Magnetotermico luci", 0, NodoImpianto.TipoNodo.CONTROLLO)
	grafo.aggiungiNodo(nodo)
	
	nodo = NodoElettrico.new("MAGN_PRESE", "Magnetotermico prese", 0, NodoImpianto.TipoNodo.CONTROLLO)
	grafo.aggiungiNodo(nodo)
	
	 # Collegamento nodi controllo principali
	grafo.aggiungiArco("ELEC_CONTATORE", "SALVAVITA")
	grafo.aggiungiArco("SALVAVITA", "MAGN_LUCI")
	grafo.aggiungiArco("SALVAVITA", "MAGN_PRESE")
	
	# Scatole di derivazione cucina
	nodo = NodoElettrico.new("CUCINA_LUCI", "Derivazione cucina", 0, NodoImpianto.TipoNodo.CONTROLLO)
	grafo.aggiungiNodo(nodo)
	nodo = NodoElettrico.new("CUCINA_PRESE", "Derivazione cucina", 0, NodoImpianto.TipoNodo.CONTROLLO)
	grafo.aggiungiNodo(nodo)
	
	# Collegamento nodi scatole derivazione cucina
	grafo.aggiungiArco("MAGN_LUCI", "CUCINA_LUCI")
	grafo.aggiungiArco("MAGN_PRESE", "CUCINA_PRESE")
	
	# Creazione interruttori e utilizzatori finali cucina
	nodo = NodoElettrico.new("INT_CUCINA", "Interruttore cucina", 0 , NodoImpianto.TipoNodo.CONTROLLO)
	grafo.aggiungiNodo(nodo)
	nodo = NodoElettrico.new("LAMP_CUCINA", "Lampadina cucina", 15, NodoImpianto.TipoNodo.TERMINALE)
	grafo.aggiungiNodo(nodo)
	nodo = NodoElettrico.new("PRESA1_CUCINA", "Presa 1 cucina", 0, NodoImpianto.TipoNodo.CONTROLLO)
	grafo.aggiungiNodo(nodo)
	nodo = NodoElettrico.new("PRESA2_CUCINA", "Presa 2 cucina", 0, NodoImpianto.TipoNodo.CONTROLLO)
	grafo.aggiungiNodo(nodo)
	nodo = NodoElettrico.new("FRIGO", "Frigorifero", 170, NodoImpianto.TipoNodo.TERMINALE)
	grafo.aggiungiNodo(nodo)
	nodo = NodoElettrico.new("FORNO", "Piano cucina", 5, NodoImpianto.TipoNodo.TERMINALE)
	nodo.trigger = false
	grafo.aggiungiNodo(nodo)
	
	# Creazione collegamenti utilizzatori finali
	grafo.aggiungiArco("CUCINA_LUCI","INT_CUCINA")
	grafo.aggiungiArco("INT_CUCINA","LAMP_CUCINA")
	grafo.aggiungiArco("CUCINA_PRESE","PRESA1_CUCINA")
	grafo.aggiungiArco("CUCINA_PRESE","PRESA2_CUCINA")
	grafo.aggiungiArco("CUCINA_PRESE","FRIGO")
	grafo.aggiungiArco("CUCINA_PRESE","FORNO")
	
	grafo.calcolaPropagation()
	
	return grafo
