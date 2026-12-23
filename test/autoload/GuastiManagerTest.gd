extends GdUnitTestSuite

# Test di GuastiManager: estrazione pesata dei nodi da guastare e limite dei guasti attivi.


func before_test() -> void:
	GuastiManager.timer.paused = true
	ImpiantiManager.elettrico = ElettricoBuilder.build()


func after_test() -> void:
	ImpiantiManager.elettrico = ElettricoBuilder.build()
	GuastiManager.timer.paused = false


func _grafo_con_pesi(pesi: Dictionary) -> GrafoImpianto:
	var grafo := GrafoImpianto.new("TEST")
	grafo.aggiungiNodo(NodoElettrico.new("SORG", "Sorgente", 0, NodoImpianto.TipoNodo.SORGENTE), true)
	for id: String in pesi:
		grafo.aggiungiNodo(NodoElettrico.new(id, id, 0, NodoImpianto.TipoNodo.TERMINALE, pesi[id]))
		grafo.aggiungiArco("SORG", id)
	return grafo


func _nodo(id: String) -> NodoElettrico:
	return ImpiantiManager.elettrico.ricercaNodo(id) as NodoElettrico


func _azzera_pesi_tranne(id_guastabile: String) -> void:
	for id: String in ImpiantiManager.elettrico.nodi:
		if id != id_guastabile:
			_nodo(id).pesoGuasto = 0.0


# --- Estrazione del nodo ---

func test_estrae_solo_nodi_con_peso_positivo() -> void:
	var grafo := _grafo_con_pesi({"A": 0.0, "B": 2.0, "C": 0.0})

	for i: int in range(50):
		assert_str(GuastiManager.estrai_nodo_da_rompere(grafo).id).is_equal("B")


func test_non_estrae_nodi_gia_guasti() -> void:
	var grafo := _grafo_con_pesi({"A": 1.0, "B": 1.0})
	(grafo.ricercaNodo("A") as NodoElettrico).condizione = NodoElettrico.Status.ROTTO

	for i: int in range(50):
		assert_str(GuastiManager.estrai_nodo_da_rompere(grafo).id).is_equal("B")


func test_nessun_candidato_restituisce_null() -> void:
	var grafo := _grafo_con_pesi({"A": 0.0, "B": 0.0})

	assert_object(GuastiManager.estrai_nodo_da_rompere(grafo)).is_null()


func test_estrazione_proporzionale_ai_pesi() -> void:
	seed(12345)
	var grafo := _grafo_con_pesi({"RARO": 1.0, "FREQUENTE": 3.0})
	var conteggio := {"RARO": 0, "FREQUENTE": 0}
	var estrazioni := 4000

	for i: int in range(estrazioni):
		conteggio[GuastiManager.estrai_nodo_da_rompere(grafo).id] += 1

	var frequenza: float = float(conteggio["FREQUENTE"]) / estrazioni
	assert_float(frequenza).is_between(0.70, 0.80)
	randomize()


# --- Generazione dei guasti ---

func test_conta_guasti() -> void:
	assert_int(GuastiManager.contaGuasti()).is_equal(0)

	_nodo("LAMP_BAGNO").condizione = NodoElettrico.Status.ROTTO
	_nodo("CUCINA_LUCI").condizione = NodoElettrico.Status.NON_ISOLATO

	assert_int(GuastiManager.contaGuasti()).is_equal(2)


func test_genera_guasto_rompe_un_solo_nodo() -> void:
	GuastiManager.genera_guasto_elettrico()

	assert_int(GuastiManager.contaGuasti()).is_equal(1)


func test_guasto_isolamento_su_nodo_con_probabilita_massima() -> void:
	_azzera_pesi_tranne("BAGNO_PRESE")
	_nodo("BAGNO_PRESE").probIsolamento = 1.0

	GuastiManager.genera_guasto_elettrico()

	assert_int(_nodo("BAGNO_PRESE").condizione).is_equal(NodoElettrico.Status.NON_ISOLATO)
	assert_bool(_nodo("BAGNO_PRESE").scoperto).is_false()
	# la dispersione fa scattare subito il salvavita
	assert_bool(_nodo("SALVAVITA").is_on()).is_false()


func test_guasto_rottura_su_nodo_con_probabilita_nulla() -> void:
	_azzera_pesi_tranne("LAMP_CUCINA")
	_nodo("LAMP_CUCINA").probIsolamento = 0.0

	GuastiManager.genera_guasto_elettrico()

	assert_int(_nodo("LAMP_CUCINA").condizione).is_equal(NodoElettrico.Status.ROTTO)
	assert_bool(_nodo("LAMP_CUCINA").is_working()).is_false()
	assert_bool(_nodo("SALVAVITA").is_on()).is_true()


func test_timer_non_supera_il_limite_di_guasti_attivi() -> void:
	_nodo("LAMP_BAGNO").condizione = NodoElettrico.Status.ROTTO
	_nodo("LAMP_CUCINA").condizione = NodoElettrico.Status.ROTTO

	GuastiManager.timerTerminato()

	assert_int(GuastiManager.contaGuasti()).is_equal(GuastiManager.max_guasti_active)


func test_timer_genera_guasto_sotto_il_limite() -> void:
	GuastiManager.timerTerminato()

	assert_int(GuastiManager.contaGuasti()).is_equal(1)


func test_timer_ricalcola_l_intervallo() -> void:
	for i: int in range(20):
		GuastiManager.timerTerminato()
		assert_float(GuastiManager.timer.wait_time).is_between(GuastiManager.min_tempo_guasti, GuastiManager.max_tempo_guasti)
		ImpiantiManager.elettrico = ElettricoBuilder.build()
