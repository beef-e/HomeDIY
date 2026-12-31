extends GdUnitTestSuite

# Test di ElettricoBuilder: struttura e stato iniziale dell'impianto elettrico della casa.

const STANZE: Array[String] = ["CUCINA", "BAGNO", "SGABUZZINO"]
const LAMPADE_PRINCIPALI: Array[String] = ["LAMP_CUCINA", "LAMP_BAGNO", "LAMP_SGABUZZINO"]

var grafo: GrafoImpianto


func before_test() -> void:
	grafo = ElettricoBuilder.build()


func _nodo(id: String) -> NodoElettrico:
	return grafo.ricercaNodo(id) as NodoElettrico


func _chiudi_tutti_i_trigger() -> void:
	for id: String in grafo.nodi:
		_nodo(id).trigger = true


# --- Struttura ---

func test_sorgente_e_il_contatore() -> void:
	assert_str(grafo.nomeImpianto).is_equal("ELETTRICO")
	assert_str(grafo.idSorgente).is_equal("ELEC_CONTATORE")
	assert_int(_nodo("ELEC_CONTATORE").tipo).is_equal(NodoImpianto.TipoNodo.SORGENTE)


func test_quadro_elettrico_collegato_in_ordine() -> void:
	assert_array(grafo.archi["ELEC_CONTATORE"]).contains_exactly(["SALVAVITA"])
	assert_array(grafo.archi["SALVAVITA"]).contains_exactly_in_any_order(["MAGN_LUCI", "MAGN_PRESE"])


func test_ogni_stanza_ha_le_scatole_di_derivazione() -> void:
	# scatolaDerivazione.gd cerca i nodi <STANZA>_LUCI e <STANZA>_PRESE
	for stanza: String in STANZE:
		for suffisso: String in ["_LUCI", "_PRESE"]:
			var nodo := _nodo(stanza + suffisso)
			assert_object(nodo).override_failure_message("Manca il nodo %s%s" % [stanza, suffisso]).is_not_null()
			assert_int(nodo.tipo).is_equal(NodoImpianto.TipoNodo.CONTROLLO)
		assert_array(grafo.archi["MAGN_LUCI"]).contains([stanza + "_LUCI"])
		assert_array(grafo.archi["MAGN_PRESE"]).contains([stanza + "_PRESE"])


func test_tutti_i_nodi_sono_raggiungibili_dal_contatore() -> void:
	_chiudi_tutti_i_trigger()

	var raggiunti: Array[String] = grafo.calcolaPropagation()

	assert_array(raggiunti).contains_exactly_in_any_order(grafo.nodi.keys())


func test_parametri_di_guasto_validi() -> void:
	for id: String in grafo.nodi:
		var nodo := _nodo(id)
		assert_float(nodo.pesoGuasto).override_failure_message("Peso negativo su %s" % id).is_greater_equal(0.0)
		assert_float(nodo.probIsolamento).override_failure_message("Probabilità fuori range su %s" % id).is_between(0.0, 1.0)


func test_contatore_e_quadro_non_si_guastano() -> void:
	for id: String in ["ELEC_CONTATORE", "SALVAVITA", "MAGN_LUCI", "MAGN_PRESE"]:
		assert_float(_nodo(id).pesoGuasto).override_failure_message("%s non dovrebbe essere guastabile" % id).is_equal(0.0)


func test_ogni_guasto_generabile_e_riparabile() -> void:
	# si riparano solo lampadine (montaSmonta) e scatole di derivazione
	for id: String in grafo.nodi:
		if _nodo(id).pesoGuasto <= 0.0:
			continue
		var riparabile: bool = id.begins_with("LAMP_") or id.ends_with("_LUCI") or id.ends_with("_PRESE")
		assert_bool(riparabile).override_failure_message("Il guasto su %s non si può riparare" % id).is_true()


func test_ogni_build_crea_un_grafo_indipendente() -> void:
	var altro: GrafoImpianto = ElettricoBuilder.build()
	_nodo("SALVAVITA").toggle()

	assert_bool(altro.ricercaNodo("SALVAVITA").is_on()).is_true()


# --- Stato iniziale ---

func test_tutto_sano_alla_partenza() -> void:
	for id: String in grafo.nodi:
		assert_int(_nodo(id).condizione).override_failure_message("%s non è sano" % id).is_equal(NodoElettrico.Status.SANO)


func test_luci_principali_accese_alla_partenza() -> void:
	for id: String in LAMPADE_PRINCIPALI:
		assert_bool(_nodo(id).is_working()).override_failure_message("%s dovrebbe essere accesa" % id).is_true()


func test_specchio_forno_e_lavatrice_spenti_alla_partenza() -> void:
	assert_bool(_nodo("LAMP_SPECCHIO").is_working()).is_false()
	assert_bool(_nodo("FORNO").is_working()).is_false()
	assert_bool(_nodo("LAVATRICE").is_working()).is_false()
	# sono alimentati: basta accenderli
	assert_bool(_nodo("FORNO").tensione).is_true()
	assert_bool(_nodo("LAVATRICE").tensione).is_true()


# --- Comportamento del quadro ---

func test_salvavita_abbassato_toglie_corrente_a_tutta_la_casa() -> void:
	_nodo("SALVAVITA").toggle()

	var raggiunti: Array[String] = grafo.calcolaPropagation()

	assert_array(raggiunti).contains_exactly(["ELEC_CONTATORE", "SALVAVITA"])
	for id: String in grafo.nodi:
		if id not in raggiunti:
			assert_bool(_nodo(id).tensione).override_failure_message("%s non dovrebbe avere tensione" % id).is_false()


func test_magnetotermico_luci_spegne_solo_le_luci() -> void:
	_nodo("MAGN_LUCI").toggle()

	grafo.calcolaPropagation()

	for id: String in LAMPADE_PRINCIPALI:
		assert_bool(_nodo(id).is_working()).override_failure_message("%s dovrebbe essere spenta" % id).is_false()
	assert_bool(_nodo("FRIGO").is_working()).is_true()


func test_magnetotermico_prese_spegne_solo_le_prese() -> void:
	_nodo("MAGN_PRESE").toggle()

	grafo.calcolaPropagation()

	assert_bool(_nodo("FRIGO").is_working()).is_false()
	assert_bool(_nodo("PRESA1_BAGNO").tensione).is_false()
	for id: String in LAMPADE_PRINCIPALI:
		assert_bool(_nodo(id).is_working()).override_failure_message("%s dovrebbe restare accesa" % id).is_true()


func test_interruttore_comanda_la_propria_lampada() -> void:
	_nodo("INT_CUCINA").toggle()

	grafo.calcolaPropagation()

	assert_bool(_nodo("LAMP_CUCINA").is_working()).is_false()
	assert_bool(_nodo("LAMP_BAGNO").is_working()).is_true()


func test_derivazione_guasta_isola_i_circuiti_della_stanza() -> void:
	_nodo("BAGNO_LUCI").condizione = NodoElettrico.Status.ROTTO

	grafo.calcolaPropagation()

	assert_bool(_nodo("LAMP_BAGNO").is_working()).is_false()
	assert_bool(_nodo("LAMP_CUCINA").is_working()).is_true()
	assert_bool(_nodo("LAVATRICE").tensione).is_true()
