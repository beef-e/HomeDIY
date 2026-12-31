extends GdUnitTestSuite

# Test di ImpiantiManager: interazioni del giocatore con l'impianto elettrico
# (interruttori, salvavita, scoperta dei guasti, sostituzione delle lampadine)
# e con quello idraulico (rubinetti, chiave generale, scoperta dei guasti).


func before_test() -> void:
	GuastiManager.timer.paused = true
	ImpiantiManager.elettrico = ElettricoBuilder.build()
	ImpiantiManager.idraulico = IdraulicoBuilder.build()
	_svuota_inventario()
	MissionManager.missioniAttive.clear()
	MissionManager.missioniCompletate.clear()


func after_test() -> void:
	ImpiantiManager.elettrico = ElettricoBuilder.build()
	ImpiantiManager.idraulico = IdraulicoBuilder.build()
	_svuota_inventario()
	MissionManager.missioniAttive.clear()
	MissionManager.missioniCompletate.clear()
	GuastiManager.timer.paused = not EventBus.in_partita


func _svuota_inventario() -> void:
	InventoryManager.inventory.clear()
	InventoryManager.index = 0


func _nodo(id: String) -> NodoElettrico:
	return ImpiantiManager.elettrico.ricercaNodo(id) as NodoElettrico


func _nodo_idr(id: String) -> NodoIdraulico:
	return ImpiantiManager.idraulico.ricercaNodo(id) as NodoIdraulico


func _spegni(id_interruttore: String) -> void:
	_nodo(id_interruttore).trigger = false
	ImpiantiManager.aggiorna_stato_elettrico()


func _seleziona_in_inventario(id: String) -> Item:
	var item := Item.new(id, id, Item.Categoria.NUOVO)
	InventoryManager.aggiungiItem(item)
	return item


# --- Interruttori e salvavita ---

func test_flip_trigger_spegne_la_lampada() -> void:
	monitor_signals(EventBus, false)

	ImpiantiManager.flip_trigger("INT_CUCINA")

	assert_bool(_nodo("INT_CUCINA").is_on()).is_false()
	assert_bool(_nodo("LAMP_CUCINA").is_working()).is_false()
	await assert_signal(EventBus).is_emitted("graph_state_changed", "ELETTRICO")


func test_flip_trigger_due_volte_ripristina_lo_stato() -> void:
	ImpiantiManager.flip_trigger("INT_CUCINA")
	ImpiantiManager.flip_trigger("INT_CUCINA")

	assert_bool(_nodo("LAMP_CUCINA").is_working()).is_true()


func test_dispersione_fa_scattare_il_salvavita() -> void:
	_nodo("BAGNO_PRESE").condizione = NodoElettrico.Status.NON_ISOLATO

	ImpiantiManager.aggiorna_stato_elettrico()

	assert_bool(_nodo("SALVAVITA").is_on()).is_false()
	assert_bool(_nodo("LAMP_CUCINA").is_working()).is_false()
	assert_bool(_nodo("FRIGO").tensione).is_false()


func test_dispersione_su_circuito_staccato_non_fa_scattare_il_salvavita() -> void:
	_nodo("MAGN_PRESE").trigger = false
	_nodo("BAGNO_PRESE").condizione = NodoElettrico.Status.NON_ISOLATO

	ImpiantiManager.aggiorna_stato_elettrico()

	assert_bool(_nodo("SALVAVITA").is_on()).is_true()
	assert_bool(_nodo("LAMP_CUCINA").is_working()).is_true()


func test_guasto_non_isolato_a_valle_di_un_altro_guasto_non_fa_scattare_il_salvavita() -> void:
	_nodo("BAGNO_PRESE").condizione = NodoElettrico.Status.ROTTO
	_nodo("PRESA1_BAGNO").condizione = NodoElettrico.Status.NON_ISOLATO

	ImpiantiManager.aggiorna_stato_elettrico()

	assert_bool(_nodo("SALVAVITA").is_on()).is_true()


# --- Scoperta dei guasti ---

func test_accendere_la_luce_rivela_la_lampadina_rotta() -> void:
	_nodo("LAMP_BAGNO").condizione = NodoElettrico.Status.ROTTO
	_spegni("INT_BAGNO")
	monitor_signals(EventBus, false)

	ImpiantiManager.flip_trigger("INT_BAGNO")

	assert_bool(_nodo("LAMP_BAGNO").scoperto).is_true()
	assert_int(MissionManager.get_numero_attive()).is_equal(1)
	await assert_signal(EventBus).is_emitted("guasto_scoperto", "ELETTRICO", "LAMP_BAGNO", any())


func test_spegnere_la_luce_non_rivela_guasti() -> void:
	_nodo("LAMP_BAGNO").condizione = NodoElettrico.Status.ROTTO

	ImpiantiManager.flip_trigger("INT_BAGNO")

	assert_bool(_nodo("LAMP_BAGNO").scoperto).is_false()
	assert_int(MissionManager.get_numero_attive()).is_equal(0)


func test_interruttore_guasto_viene_rivelato_quando_lo_si_usa() -> void:
	_nodo("INT_CUCINA").condizione = NodoElettrico.Status.ROTTO

	ImpiantiManager.flip_trigger("INT_CUCINA")

	assert_bool(_nodo("INT_CUCINA").scoperto).is_true()


func test_guasto_gia_scoperto_non_viene_notificato_di_nuovo() -> void:
	_nodo("LAMP_BAGNO").condizione = NodoElettrico.Status.ROTTO
	_nodo("LAMP_BAGNO").scoperto = true
	_spegni("INT_BAGNO")
	monitor_signals(EventBus, false)

	ImpiantiManager.flip_trigger("INT_BAGNO")

	await assert_signal(EventBus).wait_until(100).is_not_emitted("guasto_scoperto", any(), any(), any())


# --- Sostituzione lampadine ---

func test_non_si_smonta_una_lampadina_sotto_tensione() -> void:
	_nodo("LAMP_CUCINA").condizione = NodoElettrico.Status.ROTTO
	ImpiantiManager.aggiorna_stato_elettrico()
	monitor_signals(EventBus, false)

	ImpiantiManager.montaSmonta("LAMP_CUCINA")

	assert_int(_nodo("LAMP_CUCINA").condizione).is_equal(NodoElettrico.Status.ROTTO)
	assert_array(InventoryManager.inventory).is_empty()
	await assert_signal(EventBus).is_emitted("critical_failure", any(), any())
	await assert_signal(EventBus).is_emitted("feedback_azione", any(), true)


func test_smontare_lampadina_rotta_la_mette_in_inventario() -> void:
	_nodo("LAMP_CUCINA").condizione = NodoElettrico.Status.ROTTO
	_spegni("INT_CUCINA")

	ImpiantiManager.montaSmonta("LAMP_CUCINA")

	assert_int(_nodo("LAMP_CUCINA").condizione).is_equal(NodoElettrico.Status.ASSENTE)
	assert_str(InventoryManager.getSelectedItem().id).is_equal("LAMPADINA_ROTTA")


func test_smontare_lampadina_specchio_rotta() -> void:
	_nodo("LAMP_SPECCHIO").condizione = NodoElettrico.Status.ROTTO
	ImpiantiManager.aggiorna_stato_elettrico()

	ImpiantiManager.montaSmonta("LAMP_SPECCHIO")

	assert_str(InventoryManager.getSelectedItem().id).is_equal("LAMPADINA_SPECCHIO_ROTTA")


func test_inventario_pieno_impedisce_di_smontare() -> void:
	_nodo("LAMP_CUCINA").condizione = NodoElettrico.Status.ROTTO
	_spegni("INT_CUCINA")
	for i: int in range(InventoryManager.MAX_SLOTS):
		_seleziona_in_inventario("ITEM_%d" % i)

	ImpiantiManager.montaSmonta("LAMP_CUCINA")

	assert_int(_nodo("LAMP_CUCINA").condizione).is_equal(NodoElettrico.Status.ROTTO)


func test_montare_lampadina_nuova_completa_la_riparazione() -> void:
	_nodo("LAMP_CUCINA").condizione = NodoElettrico.Status.ASSENTE
	_nodo("LAMP_CUCINA").scoperto = true
	_spegni("INT_CUCINA")
	_seleziona_in_inventario("LAMPADINA_NUOVA")
	monitor_signals(EventBus, false)

	ImpiantiManager.montaSmonta("LAMP_CUCINA")

	assert_int(_nodo("LAMP_CUCINA").condizione).is_equal(NodoElettrico.Status.SANO)
	assert_bool(_nodo("LAMP_CUCINA").scoperto).is_false()
	assert_array(InventoryManager.inventory).is_empty()
	await assert_signal(EventBus).is_emitted("riparazione_completata", "ELETTRICO", "LAMP_CUCINA")

	ImpiantiManager.flip_trigger("INT_CUCINA")
	assert_bool(_nodo("LAMP_CUCINA").is_working()).is_true()


func test_specchio_rifiuta_la_lampadina_standard() -> void:
	_nodo("LAMP_SPECCHIO").condizione = NodoElettrico.Status.ASSENTE
	_seleziona_in_inventario("LAMPADINA_NUOVA")

	ImpiantiManager.montaSmonta("LAMP_SPECCHIO")

	assert_int(_nodo("LAMP_SPECCHIO").condizione).is_equal(NodoElettrico.Status.ASSENTE)
	assert_int(InventoryManager.inventory.size()).is_equal(1)


func test_specchio_accetta_la_lampadina_dedicata() -> void:
	_nodo("LAMP_SPECCHIO").condizione = NodoElettrico.Status.ASSENTE
	_seleziona_in_inventario("LAMPADINA_SPECCHIO_NUOVA")

	ImpiantiManager.montaSmonta("LAMP_SPECCHIO")

	assert_int(_nodo("LAMP_SPECCHIO").condizione).is_equal(NodoElettrico.Status.SANO)


func test_oggetto_sbagliato_non_ripara_il_portalampada() -> void:
	_nodo("LAMP_CUCINA").condizione = NodoElettrico.Status.ASSENTE
	_spegni("INT_CUCINA")
	_seleziona_in_inventario("MARTELLO")
	monitor_signals(EventBus, false)

	ImpiantiManager.montaSmonta("LAMP_CUCINA")

	assert_int(_nodo("LAMP_CUCINA").condizione).is_equal(NodoElettrico.Status.ASSENTE)
	await assert_signal(EventBus).is_emitted("feedback_azione", any(), true)


# --- Rubinetti e chiave dell'acqua ---

func test_aprire_il_rubinetto_fa_uscire_l_acqua() -> void:
	monitor_signals(EventBus, false)

	ImpiantiManager.toggle_faucet("LAVABO")

	assert_bool(_nodo_idr("LAVABO").is_working()).is_true()
	assert_bool(_nodo_idr("BIDET").is_working()).is_false()
	await assert_signal(EventBus).is_emitted("graph_state_changed", "IDRAULICO")


func test_chiudere_il_rubinetto_ferma_l_acqua() -> void:
	ImpiantiManager.toggle_faucet("LAVABO")
	ImpiantiManager.toggle_faucet("LAVABO")

	assert_bool(_nodo_idr("LAVABO").is_working()).is_false()


func test_chiave_generale_chiusa_toglie_l_acqua_a_tutta_la_casa() -> void:
	ImpiantiManager.toggle_faucet("LAVABO")
	ImpiantiManager.toggle_faucet("LAVELLO")

	ImpiantiManager.toggle_faucet("CHIAVE_GENERALE")

	for id: String in ["LAVABO", "LAVELLO"]:
		assert_bool(_nodo_idr(id).is_working()).override_failure_message("%s non dovrebbe avere acqua" % id).is_false()
		assert_int(_nodo_idr(id).statoPressione).is_equal(NodoIdraulico.Pressione.BASSA)


func test_riaprire_la_chiave_generale_ripristina_l_acqua() -> void:
	ImpiantiManager.toggle_faucet("LAVABO")
	ImpiantiManager.toggle_faucet("CHIAVE_GENERALE")
	ImpiantiManager.toggle_faucet("CHIAVE_GENERALE")

	assert_bool(_nodo_idr("LAVABO").is_working()).is_true()
	assert_int(_nodo_idr("LAVABO").statoPressione).is_equal(NodoIdraulico.Pressione.MEDIA)


# --- Guasti idraulici ---

func test_rubinetto_otturato_non_eroga() -> void:
	_nodo_idr("LAVABO").statoGuarnizione = NodoIdraulico.Guarnizione.OTTURATO

	ImpiantiManager.toggle_faucet("LAVABO")

	assert_bool(_nodo_idr("LAVABO").is_working()).is_false()


func test_rubinetto_con_perdita_eroga_a_pressione_ridotta() -> void:
	_nodo_idr("LAVABO").statoGuarnizione = NodoIdraulico.Guarnizione.PERDITA

	ImpiantiManager.toggle_faucet("LAVABO")

	assert_bool(_nodo_idr("LAVABO").is_working()).is_true()
	assert_int(_nodo_idr("LAVABO").getPressioneUscita()).is_equal(NodoIdraulico.Pressione.MEDIO_BASSA)


func test_usare_un_rubinetto_guasto_crea_la_missione() -> void:
	_nodo_idr("LAVABO").statoGuarnizione = NodoIdraulico.Guarnizione.OTTURATO
	monitor_signals(EventBus, false)

	ImpiantiManager.toggle_faucet("LAVABO")

	assert_bool(_nodo_idr("LAVABO").scoperto).is_true()
	assert_int(MissionManager.get_numero_attive()).is_equal(1)
	assert_str(MissionManager.get_lista_attive()[0]["impiantoID"]).is_equal("IDRAULICO")
	await assert_signal(EventBus).is_emitted("guasto_scoperto", "IDRAULICO", "LAVABO", any())


func test_usare_un_rubinetto_sano_non_crea_missioni() -> void:
	ImpiantiManager.toggle_faucet("LAVABO")
	ImpiantiManager.toggle_faucet("LAVABO")

	assert_int(MissionManager.get_numero_attive()).is_equal(0)


func test_lavatrice_elettrica_e_idraulica_sono_indipendenti() -> void:
	# lo stesso id compare nei due impianti
	ImpiantiManager.flip_trigger("LAVATRICE")

	assert_bool(_nodo("LAVATRICE").is_on()).is_true()
	assert_bool(_nodo_idr("LAVATRICE").is_on()).is_false()
