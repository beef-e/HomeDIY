extends GdUnitTestSuite

# Test di NodoElettrico: condizioni di funzionamento e gestione della tensione.


func _crea_nodo(tipo: NodoImpianto.TipoNodo = NodoImpianto.TipoNodo.TERMINALE) -> NodoElettrico:
	return NodoElettrico.new("LAMP", "Lampadina", 15, tipo, 10.0, 0.3)


func test_init_imposta_parametri_elettrici() -> void:
	var nodo := _crea_nodo()

	assert_int(nodo.potenza).is_equal(15)
	assert_float(nodo.pesoGuasto).is_equal(10.0)
	assert_float(nodo.probIsolamento).is_equal(0.3)
	assert_int(nodo.condizione).is_equal(NodoElettrico.Status.SANO)
	assert_bool(nodo.tensione).is_true()


func test_tensione_iniziale_configurabile() -> void:
	var nodo := NodoElettrico.new("N", "Nodo", 0, NodoImpianto.TipoNodo.CONTROLLO, 0.0, 0.0, false)

	assert_bool(nodo.tensione).is_false()


func test_peso_e_isolamento_di_default_nulli() -> void:
	var nodo := NodoElettrico.new("N", "Nodo", 0, NodoImpianto.TipoNodo.CONTROLLO)

	assert_float(nodo.pesoGuasto).is_equal(0.0)
	assert_float(nodo.probIsolamento).is_equal(0.0)


func test_funziona_se_acceso_sano_e_alimentato() -> void:
	var nodo := _crea_nodo()

	assert_bool(nodo.is_working()).is_true()


func test_non_funziona_se_spento() -> void:
	var nodo := _crea_nodo()
	nodo.toggle()

	assert_bool(nodo.is_working()).is_false()


func test_non_funziona_senza_tensione() -> void:
	var nodo := _crea_nodo()
	nodo.reset()

	assert_bool(nodo.tensione).is_false()
	assert_bool(nodo.is_working()).is_false()


func test_attiva_ripristina_la_tensione() -> void:
	var nodo := _crea_nodo()
	nodo.reset()
	nodo.attiva(nodo, "")

	assert_bool(nodo.tensione).is_true()
	assert_bool(nodo.is_working()).is_true()


func test_non_funziona_se_guasto() -> void:
	var nodo := _crea_nodo()

	for stato: NodoElettrico.Status in [NodoElettrico.Status.NON_ISOLATO, NodoElettrico.Status.ROTTO, NodoElettrico.Status.ASSENTE]:
		nodo.condizione = stato
		assert_bool(nodo.is_working()).override_failure_message("Il nodo non dovrebbe funzionare nello stato %d" % stato).is_false()
