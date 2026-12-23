extends Node

const min_tempo_guasti = 45
const max_tempo_guasti = 70
const max_guasti_active = 2

var timer: Timer

func _ready() -> void:
	timer_conf()

func timer_conf() -> void:
	timer = Timer.new()
	timer.wait_time = randf_range(min_tempo_guasti, max_tempo_guasti)
	timer.one_shot = false
	timer.autostart = true
	
	timer.timeout.connect(timerTerminato)
	
	add_child(timer)
	EventBus.game_mode_changed.connect(onGameModeChange)
	onGameModeChange(EventBus.in_partita)

func timerTerminato():
	timer.wait_time = randf_range(min_tempo_guasti, max_tempo_guasti)
	
	if not (contaGuasti()>=max_guasti_active):
		genera_guasto_elettrico()

func contaGuasti() -> int:
	var conteggio = 0
	for id: String in ImpiantiManager.elettrico.nodi:
		var nodo := ImpiantiManager.elettrico.nodi[id] as NodoElettrico
		if nodo != null and nodo.condizione != NodoElettrico.Status.SANO:
			conteggio += 1
	return conteggio

func onGameModeChange(in_partita: bool) -> void:
	if in_partita:
		timer.paused = false
		if timer.is_stopped():
			timer.start()
	else:
		timer.paused = true

func genera_guasto_elettrico() -> void:
	var nodo_bersaglio: NodoElettrico = estrai_nodo_da_rompere(ImpiantiManager.elettrico)
	if nodo_bersaglio == null:
		return
	
	# Differenzia il tipo di guasto in base alla probabilità del nodo
	if randf() < nodo_bersaglio.probIsolamento:
		nodo_bersaglio.condizione = NodoElettrico.Status.NON_ISOLATO
	else:
		nodo_bersaglio.condizione = NodoElettrico.Status.ROTTO
	
	nodo_bersaglio.scoperto = false
	ImpiantiManager.aggiorna_stato_elettrico()


func estrai_nodo_da_rompere(grafo: GrafoImpianto) -> NodoElettrico:
	var candidati: Array[NodoElettrico] = []
	var somma_pesi: float = 0.0
	
	# 1. Filtra solo i nodi elettrici attualmente SANI e rompibili
	for id: String in grafo.nodi:
		var nodo := grafo.nodi[id] as NodoElettrico
		if nodo != null and nodo.condizione == NodoElettrico.Status.SANO and nodo.pesoGuasto > 0.0:
			candidati.append(nodo)
			somma_pesi += nodo.pesoGuasto
	
	if candidati.is_empty() or somma_pesi <= 0.0:
		return null
	
	# 2. Estrai un numero casuale tra 0 e la somma totale dei pesi
	var valore_estratto: float = randf_range(0.0, somma_pesi)
	var accumulatore: float = 0.0
	
	# 3. Individua il nodo corrispondente all'intervallo estratto
	for nodo: NodoElettrico in candidati:
		accumulatore += nodo.pesoGuasto
		if valore_estratto <= accumulatore:
			return nodo
	
	return candidati.back()

# Metodo temporaneo solo per testare in fase di sviluppo (rimuovere prima della consegna)
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_G:
			#ImpiantiManager.elettrico.ricercaNodo("BAGNO_PRESE").condizione = NodoElettrico.Status.NON_ISOLATO
			timerTerminato()
			print("[DEBUG] Guasti attivi con il test: ", contaGuasti())
			for id: String in ImpiantiManager.elettrico.nodi:
				var nodo := ImpiantiManager.elettrico.nodi[id] as NodoElettrico
				if nodo != null and nodo.condizione != NodoElettrico.Status.SANO:
					print(nodo.id)
				if nodo != null and nodo.condizione == NodoElettrico.Status.NON_ISOLATO:
					print(ImpiantiManager.elettrico.ricercaNodo("SALVAVITA").trigger)
