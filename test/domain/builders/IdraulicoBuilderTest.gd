extends GdUnitTestSuite

# Test di IdraulicoBuilder: struttura e stato iniziale dell'impianto idraulico della casa.

const TERMINALI_BAGNO: Array[String] = ["SCALDABAGNO", "LAVABO", "VASCA", "WC", "BIDET", "LAVATRICE"]
# Sanitari con la vista per sturare lo scarico (data/sanitari)
const STURABILI: Array[String] = ["LAVABO", "VASCA", "BIDET", "LAVELLO"]
# Elementi con la vista per riparare la perdita (bagno.gd e cucina.gd)
const PERDITE_RIPARABILI: Array[String] = ["LAVABO", "VASCA", "BIDET", "LAVELLO", "WC", "LAVATRICE"]

var grafo: GrafoImpianto


func before_test() -> void:
	grafo = IdraulicoBuilder.build()
	ImpiantiManager.idraulico = grafo


func after_test() -> void:
	ImpiantiManager.idraulico = IdraulicoBuilder.build()


func _nodo(id: String) -> NodoIdraulico:
	return grafo.ricercaNodo(id) as NodoIdraulico


# --- Struttura ---

func test_sorgente_e_la_chiave_generale() -> void:
	assert_str(grafo.nomeImpianto).is_equal("IDRAULICO")
	assert_str(grafo.idSorgente).is_equal("CHIAVE_GENERALE")
	assert_int(_nodo("CHIAVE_GENERALE").tipo).is_equal(NodoImpianto.TipoNodo.SORGENTE)
	assert_array(grafo.archi["CHIAVE_GENERALE"]).contains_exactly_in_any_order(["CHIAVE_BAGNO", "CHIAVE_CUCINA"])


func test_ogni_stanza_ha_i_propri_terminali() -> void:
	assert_array(grafo.archi["CHIAVE_BAGNO"]).contains_exactly_in_any_order(TERMINALI_BAGNO)
	assert_array(grafo.archi["CHIAVE_CUCINA"]).contains_exactly(["LAVELLO"])


func test_i_sanitari_confluiscono_nello_scarico() -> void:
	for id: String in ["LAVABO", "VASCA", "WC", "BIDET", "LAVATRICE", "LAVELLO"]:
		assert_array(grafo.archi[id]).override_failure_message("%s non è collegato allo scarico" % id).contains_exactly(["SCARICO"])


func test_tutti_i_nodi_sono_raggiungibili_dalla_chiave_generale() -> void:
	var raggiunti: Array[String] = grafo.calcolaPropagation()

	assert_array(raggiunti).contains_exactly_in_any_order(grafo.nodi.keys())


func test_ogni_build_crea_un_grafo_indipendente() -> void:
	var altro: GrafoImpianto = IdraulicoBuilder.build()
	_nodo("LAVABO").toggle()

	assert_bool(altro.ricercaNodo("LAVABO").is_on()).is_false()


# --- Parametri di guasto ---

func test_parametri_di_guasto_validi() -> void:
	for id: String in grafo.nodi:
		assert_float(_nodo(id).pesoGuasto).override_failure_message("Peso negativo su %s" % id).is_greater_equal(0.0)
		assert_float(_nodo(id).prob_perdita).override_failure_message("Probabilità fuori range su %s" % id).is_between(0.0, 1.0)


func test_ogni_guasto_generabile_e_riparabile() -> void:
	for id: String in grafo.nodi:
		var nodo := _nodo(id)
		if nodo.pesoGuasto <= 0.0:
			continue
		if nodo.prob_perdita > 0.0:
			assert_array(PERDITE_RIPARABILI).override_failure_message("La perdita su %s non si può riparare" % id).contains([id])
		if nodo.prob_perdita < 1.0:
			assert_array(STURABILI).override_failure_message("L'ostruzione su %s non si può riparare" % id).contains([id])


# --- Stato iniziale ---

func test_tutto_integro_e_rubinetti_chiusi_alla_partenza() -> void:
	for id: String in grafo.nodi:
		assert_bool(_nodo(id).sano()).override_failure_message("%s non è integro" % id).is_true()
		if _nodo(id).tipo == NodoImpianto.TipoNodo.TERMINALE:
			assert_bool(_nodo(id).is_on()).override_failure_message("%s dovrebbe essere chiuso" % id).is_false()


# --- Comportamento delle chiavi ---

func test_chiave_del_bagno_non_toglie_l_acqua_alla_cucina() -> void:
	_nodo("CHIAVE_BAGNO").toggle()

	grafo.calcolaPropagation()

	for id: String in TERMINALI_BAGNO:
		assert_int(_nodo(id).statoPressione).override_failure_message("%s dovrebbe essere senza acqua" % id).is_equal(NodoIdraulico.Pressione.BASSA)
	assert_int(_nodo("LAVELLO").statoPressione).is_equal(NodoIdraulico.Pressione.MEDIA)


func test_chiave_generale_chiusa_toglie_l_acqua_ovunque() -> void:
	_nodo("CHIAVE_GENERALE").toggle()

	var raggiunti: Array[String] = grafo.calcolaPropagation()

	assert_array(raggiunti).contains_exactly(["CHIAVE_GENERALE"])
	for id: String in TERMINALI_BAGNO + ["LAVELLO"]:
		assert_bool(_nodo(id).haAcqua()).override_failure_message("%s non dovrebbe avere acqua" % id).is_false()
