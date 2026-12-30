class_name ElettricoBuilder
extends Node

static func build() -> GrafoImpianto: 
	var grafo: GrafoImpianto = GrafoImpianto.new("ELETTRICO")
	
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
	nodo = NodoElettrico.new("CUCINA_LUCI", "Derivazione cucina", 0, NodoImpianto.TipoNodo.CONTROLLO, 1.0, 0.8)
	grafo.aggiungiNodo(nodo)
	nodo = NodoElettrico.new("CUCINA_PRESE", "Derivazione cucina", 0, NodoImpianto.TipoNodo.CONTROLLO, 1.0, 0.8)
	grafo.aggiungiNodo(nodo)
	
	# Collegamento nodi scatole derivazione cucina
	grafo.aggiungiArco("MAGN_LUCI", "CUCINA_LUCI")
	grafo.aggiungiArco("MAGN_PRESE", "CUCINA_PRESE")
	
	# Creazione interruttori e utilizzatori finali cucina
	nodo = NodoElettrico.new("INT_CUCINA", "Interruttore cucina", 0 , NodoImpianto.TipoNodo.CONTROLLO, 0, 0.1) # Peso calcolato 4
	grafo.aggiungiNodo(nodo)
	nodo = NodoElettrico.new("LAMP_CUCINA", "Lampadina cucina", 15, NodoImpianto.TipoNodo.TERMINALE, 10.0)
	grafo.aggiungiNodo(nodo)
	nodo = NodoElettrico.new("PRESA1_CUCINA", "Presa 1 cucina", 0, NodoImpianto.TipoNodo.CONTROLLO, 0, 0.5) # Peso calcolato 4
	grafo.aggiungiNodo(nodo)
	nodo = NodoElettrico.new("PRESA2_CUCINA", "Presa 2 cucina", 0, NodoImpianto.TipoNodo.CONTROLLO, 0, 0.5) # Peso calcolato 4
	grafo.aggiungiNodo(nodo)
	nodo = NodoElettrico.new("FRIGO", "Frigorifero", 170, NodoImpianto.TipoNodo.TERMINALE) #Guastabile 0 in qsuanto non previsti sprite o interazioni
	grafo.aggiungiNodo(nodo)
	nodo = NodoElettrico.new("FORNO", "Piano cucina", 5, NodoImpianto.TipoNodo.TERMINALE, 0)  # Peso calcolato 4
	nodo.trigger = false
	grafo.aggiungiNodo(nodo)
	
	# Creazione collegamenti utilizzatori finali
	grafo.aggiungiArco("CUCINA_LUCI","INT_CUCINA")
	grafo.aggiungiArco("INT_CUCINA","LAMP_CUCINA")
	grafo.aggiungiArco("CUCINA_PRESE","PRESA1_CUCINA")
	grafo.aggiungiArco("CUCINA_PRESE","PRESA2_CUCINA")
	grafo.aggiungiArco("CUCINA_PRESE","FRIGO")
	grafo.aggiungiArco("CUCINA_PRESE","FORNO")
	
	
	### BAGNO ###
	nodo = NodoElettrico.new("BAGNO_LUCI", "Derivazione bagno", 0, NodoImpianto.TipoNodo.CONTROLLO, 1.0, 0.8)
	grafo.aggiungiNodo(nodo)
	nodo = NodoElettrico.new("BAGNO_PRESE", "Derivazione bagno", 0, NodoImpianto.TipoNodo.CONTROLLO, 1.0, 0.8)
	grafo.aggiungiNodo(nodo)
	nodo = NodoElettrico.new("INT_BAGNO", "Interruttore bagno", 0, NodoImpianto.TipoNodo.CONTROLLO, 0, 0.1) # Peso calcolato 4
	grafo.aggiungiNodo(nodo)
	nodo = NodoElettrico.new("LAMP_BAGNO", "Lampadina bagno", 15, NodoImpianto.TipoNodo.TERMINALE, 10.0)
	grafo.aggiungiNodo(nodo)
	nodo = NodoElettrico.new("INT_BAGNO_SPECCHIO", "Interruttore bagno specchio", 0, NodoImpianto.TipoNodo.CONTROLLO, 0, 0.1)  # Peso calcolato 4
	nodo.trigger = false
	grafo.aggiungiNodo(nodo)
	nodo = NodoElettrico.new("LAMP_SPECCHIO", "Lampadina specchio", 10, NodoImpianto.TipoNodo.TERMINALE, 10.0)
	grafo.aggiungiNodo(nodo)
	nodo = NodoElettrico.new("LAVATRICE", "Lavatrice", 500, NodoImpianto.TipoNodo.TERMINALE, 0) # Peso calcolato 2
	nodo.trigger = false
	grafo.aggiungiNodo(nodo)
	nodo = NodoElettrico.new("PRESA1_BAGNO", "Presa 1 bagno", 0, NodoImpianto.TipoNodo.CONTROLLO, 0, 0.5)  # Peso calcolato 4
	grafo.aggiungiNodo(nodo)
	nodo = NodoElettrico.new("PRESA2_BAGNO", "Presa 2 bagno", 0, NodoImpianto.TipoNodo.CONTROLLO, 0, 0.5)  # Peso calcolato 4
	grafo.aggiungiNodo(nodo)
	nodo = NodoElettrico.new("SCALDABAGNO", "Scaldabagno", 1200, NodoImpianto.TipoNodo.TERMINALE, 0) # Peso calcolato 2
	
	grafo.aggiungiArco("MAGN_LUCI","BAGNO_LUCI")
	grafo.aggiungiArco("MAGN_PRESE","BAGNO_PRESE")
	grafo.aggiungiArco("BAGNO_LUCI","INT_BAGNO")
	grafo.aggiungiArco("INT_BAGNO","LAMP_BAGNO")
	grafo.aggiungiArco("BAGNO_LUCI","INT_BAGNO_SPECCHIO")
	grafo.aggiungiArco("INT_BAGNO_SPECCHIO","LAMP_SPECCHIO")
	grafo.aggiungiArco("BAGNO_PRESE","PRESA1_BAGNO")
	grafo.aggiungiArco("BAGNO_PRESE","PRESA2_BAGNO")
	grafo.aggiungiArco("BAGNO_PRESE","LAVATRICE")
	grafo.aggiungiArco("BAGNO_PRESE","SCALDABAGNO")
	
	nodo = NodoElettrico.new("SGABUZZINO_LUCI", "Derivazione sgabuzzino", 0, NodoImpianto.TipoNodo.CONTROLLO, 1.0, 0.8)
	grafo.aggiungiNodo(nodo)
	nodo = NodoElettrico.new("SGABUZZINO_PRESE", "Derivazione sgabuzzino", 0, NodoImpianto.TipoNodo.CONTROLLO, 1.0, 0.8)
	grafo.aggiungiNodo(nodo)
	
	grafo.aggiungiArco("MAGN_LUCI", "SGABUZZINO_LUCI")
	grafo.aggiungiArco("MAGN_PRESE", "SGABUZZINO_PRESE")
	
	nodo = NodoElettrico.new("INT_SGABUZZINO", "Interruttore sgabuzzino", 0, NodoImpianto.TipoNodo.CONTROLLO, 0, 0.1) # Peso calcolato 4
	grafo.aggiungiNodo(nodo)
	nodo = NodoElettrico.new("LAMP_SGABUZZINO", "Lampadina sgabuzzino", 0, NodoImpianto.TipoNodo.TERMINALE, 10)
	grafo.aggiungiNodo(nodo)
	
	grafo.aggiungiArco("SGABUZZINO_LUCI", "INT_SGABUZZINO")
	grafo.aggiungiArco("INT_SGABUZZINO", "LAMP_SGABUZZINO")
	
	nodo = NodoElettrico.new("PRESA1_SGABUZZINO", "Presa 1 sgabuzzino", 0, NodoImpianto.TipoNodo.CONTROLLO, 0, 0.5)  # Peso calcolato 4
	grafo.aggiungiNodo(nodo)
	
	grafo.aggiungiArco("SGABUZZINO_PRESE", "PRESA1_SGABUZZINO")
	
	grafo.calcolaPropagation()
	
	return grafo
