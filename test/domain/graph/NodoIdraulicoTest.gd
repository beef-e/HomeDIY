extends GdUnitTestSuite

# Test di NodoIdraulico: pressione, effetto dei guasti e propagazione dal nodo a monte.


func after_test() -> void:
	ImpiantiManager.idraulico = IdraulicoBuilder.build()


func _terminale() -> NodoIdraulico:
	return NodoIdraulico.new("RUB", "Rubinetto", NodoImpianto.TipoNodo.TERMINALE, 1.5, 0.4)


# attiva() cerca il nodo a monte in ImpiantiManager.idraulico
func _grafo_in_serie() -> GrafoImpianto:
	var grafo := GrafoImpianto.new("IDRAULICO")
	grafo.aggiungiNodo(NodoIdraulico.new("SORG", "Sorgente", NodoImpianto.TipoNodo.SORGENTE), true)
	grafo.aggiungiNodo(NodoIdraulico.new("CHIAVE", "Chiave", NodoImpianto.TipoNodo.CONTROLLO))
	grafo.aggiungiNodo(_terminale())
	grafo.aggiungiArco("SORG", "CHIAVE")
	grafo.aggiungiArco("CHIAVE", "RUB")
	ImpiantiManager.idraulico = grafo
	return grafo


# --- Stato iniziale ---

func test_init_imposta_parametri_idraulici() -> void:
	var nodo := _terminale()

	assert_float(nodo.pesoGuasto).is_equal(1.5)
	assert_float(nodo.prob_perdita).is_equal(0.4)
	assert_int(nodo.statoGuarnizione).is_equal(NodoIdraulico.Guarnizione.INTEGRA)
	assert_int(nodo.statoPressione).is_equal(NodoIdraulico.Pressione.MEDIA)
	assert_bool(nodo.sano()).is_true()


func test_terminali_chiusi_e_controlli_aperti_alla_creazione() -> void:
	assert_bool(_terminale().is_on()).is_false()
	assert_bool(NodoIdraulico.new("C", "Chiave", NodoImpianto.TipoNodo.CONTROLLO).is_on()).is_true()
	assert_bool(NodoIdraulico.new("S", "Sorgente", NodoImpianto.TipoNodo.SORGENTE).is_on()).is_true()


# --- Funzionamento ---

func test_funziona_solo_se_aperto() -> void:
	var nodo := _terminale()
	assert_bool(nodo.is_working()).is_false()

	nodo.toggle()

	assert_bool(nodo.is_working()).is_true()


func test_non_funziona_senza_pressione() -> void:
	var nodo := _terminale()
	nodo.toggle()
	nodo.reset()

	assert_int(nodo.statoPressione).is_equal(NodoIdraulico.Pressione.BASSA)
	assert_bool(nodo.is_working()).is_false()


# --- Effetto dei guasti ---

func test_perdita_riduce_la_pressione_di_un_livello() -> void:
	var nodo := _terminale()
	nodo.toggle()
	nodo.statoGuarnizione = NodoIdraulico.Guarnizione.PERDITA

	assert_int(nodo.getPressioneUscita()).is_equal(NodoIdraulico.Pressione.MEDIO_BASSA)
	assert_bool(nodo.is_working()).is_true()
	assert_bool(nodo.sano()).is_false()


func test_ostruzione_blocca_l_acqua() -> void:
	var nodo := _terminale()
	nodo.toggle()
	nodo.statoGuarnizione = NodoIdraulico.Guarnizione.OTTURATO

	assert_int(nodo.getPressioneUscita()).is_equal(NodoIdraulico.Pressione.BASSA)
	assert_bool(nodo.is_working()).is_false()
	assert_bool(nodo.sano()).is_false()


func test_pressione_in_uscita_non_scende_sotto_il_minimo() -> void:
	var nodo := _terminale()

	for guasto: NodoIdraulico.Guarnizione in [NodoIdraulico.Guarnizione.PERDITA, NodoIdraulico.Guarnizione.OTTURATO]:
		nodo.statoGuarnizione = guasto
		nodo.reset()
		assert_int(nodo.getPressioneUscita()).is_equal(NodoIdraulico.Pressione.BASSA)


func test_descrizione_del_guasto() -> void:
	var nodo := _terminale()
	assert_str(nodo.getGuastoDescription()).is_empty()

	nodo.statoGuarnizione = NodoIdraulico.Guarnizione.PERDITA
	assert_str(nodo.getGuastoDescription()).is_equal("Perdita d'acqua su: Rubinetto")

	nodo.statoGuarnizione = NodoIdraulico.Guarnizione.OTTURATO
	assert_str(nodo.getGuastoDescription()).is_equal("Ostruzione su: Rubinetto")


# --- Sorgente ---

func test_solo_la_sorgente_cambia_pressione() -> void:
	var sorgente := NodoIdraulico.new("S", "Sorgente", NodoImpianto.TipoNodo.SORGENTE)
	var terminale := _terminale()

	sorgente.cambiaPressioneDelta(1)
	terminale.cambiaPressioneDelta(1)

	assert_int(sorgente.statoPressione).is_equal(NodoIdraulico.Pressione.MEDIO_ALTA)
	assert_int(terminale.statoPressione).is_equal(NodoIdraulico.Pressione.MEDIA)


func test_pressione_della_sorgente_resta_nei_limiti() -> void:
	var sorgente := NodoIdraulico.new("S", "Sorgente", NodoImpianto.TipoNodo.SORGENTE)

	sorgente.cambiaPressioneDelta(10)
	assert_int(sorgente.statoPressione).is_equal(NodoIdraulico.Pressione.ALTA)

	sorgente.cambiaPressioneDelta(-10)
	assert_int(sorgente.statoPressione).is_equal(NodoIdraulico.Pressione.BASSA)


func test_reset_non_azzera_la_sorgente() -> void:
	var sorgente := NodoIdraulico.new("S", "Sorgente", NodoImpianto.TipoNodo.SORGENTE)

	sorgente.reset()

	assert_int(sorgente.statoPressione).is_equal(NodoIdraulico.Pressione.MEDIA)


# --- Propagazione ---

func test_la_pressione_arriva_dal_nodo_a_monte() -> void:
	var grafo := _grafo_in_serie()
	(grafo.ricercaNodo("SORG") as NodoIdraulico).cambiaPressioneDelta(2)

	grafo.calcolaPropagation()

	assert_int((grafo.ricercaNodo("RUB") as NodoIdraulico).statoPressione).is_equal(NodoIdraulico.Pressione.ALTA)


func test_guasto_a_monte_riduce_la_pressione_a_valle() -> void:
	var grafo := _grafo_in_serie()
	(grafo.ricercaNodo("CHIAVE") as NodoIdraulico).statoGuarnizione = NodoIdraulico.Guarnizione.PERDITA

	grafo.calcolaPropagation()

	assert_int((grafo.ricercaNodo("RUB") as NodoIdraulico).statoPressione).is_equal(NodoIdraulico.Pressione.MEDIO_BASSA)


func test_chiave_chiusa_isola_il_rubinetto() -> void:
	var grafo := _grafo_in_serie()
	grafo.ricercaNodo("CHIAVE").toggle()

	var raggiunti: Array[String] = grafo.calcolaPropagation()

	assert_array(raggiunti).contains_exactly(["SORG", "CHIAVE"])
	assert_int((grafo.ricercaNodo("RUB") as NodoIdraulico).statoPressione).is_equal(NodoIdraulico.Pressione.BASSA)
