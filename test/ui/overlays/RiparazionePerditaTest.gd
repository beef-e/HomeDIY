extends GdUnitTestSuite

# Test di RiparazionePerdita: sostituzione della guarnizione su un tubo che perde.

const SCENA: PackedScene = preload("res://src/ui/overlays/RiparazionePerdita.tscn")


func before_test() -> void:
	GuastiManager.timer.paused = true
	_ripristina()


func after_test() -> void:
	OverlayManager.closeAll()
	_ripristina()
	GuastiManager.timer.paused = not EventBus.in_partita


func _ripristina() -> void:
	ImpiantiManager.idraulico = IdraulicoBuilder.build()
	InventoryManager.inventory.clear()
	InventoryManager.index = 0
	MissionManager.missioniAttive.clear()
	MissionManager.missioniCompletate.clear()


func _wc() -> NodoIdraulico:
	return ImpiantiManager.idraulico.ricercaNodo("WC") as NodoIdraulico


func _guasta() -> void:
	_wc().statoGuarnizione = NodoIdraulico.Guarnizione.PERDITA
	ImpiantiManager.aggiorna_stato_idraulico()


func _apri() -> BaseOverlay:
	OverlayManager.apriOverlay(SCENA, {"nodo_id": "WC"})
	return OverlayManager.getFirstScene()


func _impugna(id: String) -> void:
	InventoryManager.inventory.clear()
	InventoryManager.aggiungiItem(Item.new(id, id, Item.Categoria.ATTREZZO))


func test_tubo_sano_non_richiede_interventi() -> void:
	var vista := _apri()

	assert_int(vista.stato).is_equal(vista.StatoRiparazione.CHIUSO_SANO)
	assert_object(vista.immagine_tubo.texture).is_same(vista.tex_riparato)


func test_perdita_visibile_all_apertura() -> void:
	_guasta()

	var vista := _apri()

	assert_int(vista.stato).is_equal(vista.StatoRiparazione.CHIUSO_PERDITA)
	assert_object(vista.immagine_tubo.texture).is_same(vista.tex_perdita)


func test_con_l_acqua_aperta_non_si_interviene() -> void:
	_guasta()
	var vista := _apri()
	_impugna("CHIAVE_INGLESE")
	monitor_signals(EventBus, false)

	vista.buttonClick()

	assert_int(vista.stato).is_equal(vista.StatoRiparazione.CHIUSO_PERDITA)
	await assert_signal(EventBus).is_emitted("feedback_azione", "Chiudi prima la chiave dell'acqua!", true)


func test_attrezzo_sbagliato_non_apre_il_raccordo() -> void:
	_guasta()
	ImpiantiManager.toggle_faucet("CHIAVE_GENERALE")
	var vista := _apri()
	_impugna("MARTELLO")

	vista.buttonClick()

	assert_int(vista.stato).is_equal(vista.StatoRiparazione.CHIUSO_PERDITA)


func test_sequenza_completa_ripara_la_perdita() -> void:
	_guasta()
	ImpiantiManager.scopriGuasto(_wc())
	ImpiantiManager.toggle_faucet("CHIAVE_GENERALE")
	var vista := _apri()

	_impugna("CHIAVE_INGLESE")
	vista.buttonClick()
	assert_int(vista.stato).is_equal(vista.StatoRiparazione.APERTO_USURATA)

	_impugna("GUARNIZIONI")
	vista.buttonClick()
	assert_int(vista.stato).is_equal(vista.StatoRiparazione.APERTO_NUOVA)
	assert_int(_wc().statoGuarnizione).is_equal(NodoIdraulico.Guarnizione.PERDITA)

	_impugna("CHIAVE_INGLESE")
	vista.buttonClick()
	assert_int(vista.stato).is_equal(vista.StatoRiparazione.CHIUSO_SANO)
	assert_int(_wc().statoGuarnizione).is_equal(NodoIdraulico.Guarnizione.INTEGRA)
	assert_int(MissionManager.get_numero_attive()).is_equal(0)
	assert_int(MissionManager.missioniCompletate.size()).is_equal(1)


func test_senza_guarnizione_nuova_non_si_prosegue() -> void:
	_guasta()
	ImpiantiManager.toggle_faucet("CHIAVE_GENERALE")
	var vista := _apri()
	_impugna("CHIAVE_INGLESE")
	vista.buttonClick()

	vista.buttonClick()

	assert_int(vista.stato).is_equal(vista.StatoRiparazione.APERTO_USURATA)
