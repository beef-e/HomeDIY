extends GdUnitTestSuite

# Test di GrafoImpianto: costruzione del grafo e propagazione BFS della tensione.
#
# Grafo di riferimento usato nella maggior parte dei test:
#
#   SORG ──> QUADRO ──> LAMP_A
#                └────> INT_B ──> LAMP_B

var grafo: GrafoImpianto


func before_test() -> void:
	grafo = GrafoImpianto.new("TEST")
	grafo.aggiungiNodo(NodoElettrico.new("SORG", "Sorgente", 3000, NodoImpianto.TipoNodo.SORGENTE), true)
	grafo.aggiungiNodo(NodoElettrico.new("QUADRO", "Quadro", 0, NodoImpianto.TipoNodo.CONTROLLO))
	grafo.aggiungiNodo(NodoElettrico.new("LAMP_A", "Lampada A", 10, NodoImpianto.TipoNodo.TERMINALE))
	grafo.aggiungiNodo(NodoElettrico.new("INT_B", "Interruttore B", 0, NodoImpianto.TipoNodo.CONTROLLO))
	grafo.aggiungiNodo(NodoElettrico.new("LAMP_B", "Lampada B", 10, NodoImpianto.TipoNodo.TERMINALE))
	grafo.aggiungiArco("SORG", "QUADRO")
	grafo.aggiungiArco("QUADRO", "LAMP_A")
	grafo.aggiungiArco("QUADRO", "INT_B")
	grafo.aggiungiArco("INT_B", "LAMP_B")


func _nodo(id: String) -> NodoElettrico:
	return grafo.ricercaNodo(id) as NodoElettrico


# --- Costruzione ---

func test_aggiungi_nodo_registra_nodo_e_lista_archi() -> void:
	assert_int(grafo.nodi.size()).is_equal(5)
	assert_bool(grafo.archi.has("LAMP_A")).is_true()
	assert_array(grafo.archi["LAMP_A"]).is_empty()


func test_aggiungi_nodo_sorgente_imposta_id_sorgente() -> void:
	assert_str(grafo.idSorgente).is_equal("SORG")


func test_aggiungi_arco_ignora_duplicati() -> void:
	grafo.aggiungiArco("SORG", "QUADRO")

	assert_array(grafo.archi["SORG"]).contains_exactly(["QUADRO"])


func test_aggiungi_arco_ignora_nodi_inesistenti() -> void:
	grafo.aggiungiArco("SORG", "FANTASMA")
	grafo.aggiungiArco("FANTASMA", "SORG")

	assert_array(grafo.archi["SORG"]).contains_exactly(["QUADRO"])
	assert_bool(grafo.archi.has("FANTASMA")).is_false()


func test_ricerca_nodo() -> void:
	assert_str(grafo.ricercaNodo("INT_B").nome).is_equal("Interruttore B")
	assert_object(grafo.ricercaNodo("FANTASMA")).is_null()


# --- Propagazione ---

func test_propagazione_raggiunge_tutti_i_nodi_in_ordine_bfs() -> void:
	var raggiunti: Array[String] = grafo.calcolaPropagation()

	assert_array(raggiunti).contains_exactly(["SORG", "QUADRO", "LAMP_A", "INT_B", "LAMP_B"])
	for id: String in raggiunti:
		assert_bool(_nodo(id).tensione).override_failure_message("%s dovrebbe essere alimentato" % id).is_true()


func test_controllo_aperto_blocca_i_discendenti() -> void:
	_nodo("INT_B").toggle()

	var raggiunti: Array[String] = grafo.calcolaPropagation()

	# l'interruttore riceve tensione ma non la lascia passare
	assert_array(raggiunti).contains_exactly(["SORG", "QUADRO", "LAMP_A", "INT_B"])
	assert_bool(_nodo("INT_B").tensione).is_true()
	assert_bool(_nodo("LAMP_B").tensione).is_false()
	assert_bool(_nodo("LAMP_B").is_working()).is_false()
	assert_bool(_nodo("LAMP_A").is_working()).is_true()


func test_controllo_a_monte_aperto_isola_tutto_il_ramo() -> void:
	_nodo("QUADRO").toggle()

	var raggiunti: Array[String] = grafo.calcolaPropagation()

	assert_array(raggiunti).contains_exactly(["SORG", "QUADRO"])
	for id: String in ["LAMP_A", "INT_B", "LAMP_B"]:
		assert_bool(_nodo(id).tensione).override_failure_message("%s non dovrebbe essere alimentato" % id).is_false()


func test_controllo_guasto_blocca_la_propagazione() -> void:
	_nodo("INT_B").condizione = NodoElettrico.Status.ROTTO

	grafo.calcolaPropagation()

	assert_bool(_nodo("LAMP_B").tensione).is_false()


func test_terminale_spento_resta_alimentato_ma_non_funziona() -> void:
	_nodo("LAMP_A").toggle()

	grafo.calcolaPropagation()

	assert_bool(_nodo("LAMP_A").tensione).is_true()
	assert_bool(_nodo("LAMP_A").is_working()).is_false()


func test_propagazione_ricalcola_da_zero_a_ogni_chiamata() -> void:
	_nodo("QUADRO").toggle()
	grafo.calcolaPropagation()
	assert_bool(_nodo("LAMP_B").tensione).is_false()

	_nodo("QUADRO").toggle()
	grafo.calcolaPropagation()

	assert_bool(_nodo("LAMP_B").tensione).is_true()
	assert_bool(_nodo("LAMP_B").is_working()).is_true()


func test_propagazione_parte_da_tutte_le_sorgenti() -> void:
	grafo.aggiungiNodo(NodoElettrico.new("GEN", "Generatore", 1000, NodoImpianto.TipoNodo.SORGENTE))
	grafo.aggiungiNodo(NodoElettrico.new("LAMP_C", "Lampada C", 10, NodoImpianto.TipoNodo.TERMINALE))
	grafo.aggiungiArco("GEN", "LAMP_C")

	var raggiunti: Array[String] = grafo.calcolaPropagation()

	assert_array(raggiunti).contains(["GEN", "LAMP_C"])
	assert_bool(_nodo("LAMP_C").is_working()).is_true()


func test_propagazione_visita_ogni_nodo_una_sola_volta_anche_con_cicli() -> void:
	grafo.aggiungiArco("LAMP_B", "QUADRO")
	grafo.aggiungiArco("INT_B", "LAMP_A")

	var raggiunti: Array[String] = grafo.calcolaPropagation()

	assert_int(raggiunti.size()).is_equal(5)
	assert_array(raggiunti).contains_exactly_in_any_order(["SORG", "QUADRO", "LAMP_A", "INT_B", "LAMP_B"])


func test_nodo_scollegato_non_viene_alimentato() -> void:
	grafo.aggiungiNodo(NodoElettrico.new("ISOLATO", "Nodo isolato", 10, NodoImpianto.TipoNodo.TERMINALE))

	var raggiunti: Array[String] = grafo.calcolaPropagation()

	assert_array(raggiunti).not_contains(["ISOLATO"])
	assert_bool(_nodo("ISOLATO").tensione).is_false()


func test_grafo_vuoto_non_raggiunge_nulla() -> void:
	var vuoto := GrafoImpianto.new("VUOTO")

	assert_array(vuoto.calcolaPropagation()).is_empty()


# --- Percorsi ---

func test_percorso_da_sorgente() -> void:
	grafo.calcolaPropagation()

	assert_array(grafo.percorsoDaSorgente("LAMP_B")).contains_exactly(["SORG", "QUADRO", "INT_B", "LAMP_B"])
	assert_array(grafo.percorsoDaSorgente("SORG")).contains_exactly(["SORG"])


func test_percorso_vuoto_per_nodi_non_raggiunti_o_inesistenti() -> void:
	_nodo("INT_B").toggle()
	grafo.calcolaPropagation()

	assert_array(grafo.percorsoDaSorgente("LAMP_B")).is_empty()
	assert_array(grafo.percorsoDaSorgente("FANTASMA")).is_empty()
	assert_array(grafo.percorsoDaSorgente("")).is_empty()
