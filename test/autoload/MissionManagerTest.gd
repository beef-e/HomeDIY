extends GdUnitTestSuite

# Test di MissionManager: creazione delle missioni dai guasti scoperti e chiusura a riparazione completata.


func before_test() -> void:
	_reset()


func after_test() -> void:
	_reset()


func _reset() -> void:
	MissionManager.missioniAttive.clear()
	MissionManager.missioniCompletate.clear()


func test_guasto_scoperto_crea_una_missione() -> void:
	monitor_signals(EventBus, false)

	EventBus.guasto_scoperto.emit("ELETTRICO", "LAMP_BAGNO", "Guasto rilevato su: Lampadina bagno")

	assert_int(MissionManager.get_numero_attive()).is_equal(1)
	var missione: Dictionary = MissionManager.get_lista_attive()[0]
	assert_str(missione["impiantoID"]).is_equal("ELETTRICO")
	assert_str(missione["nodoID"]).is_equal("LAMP_BAGNO")
	assert_str(missione["descrizione"]).is_equal("Guasto rilevato su: Lampadina bagno")
	await assert_signal(EventBus).is_emitted("mission_update", 1)


func test_stesso_guasto_non_duplica_la_missione() -> void:
	EventBus.guasto_scoperto.emit("ELETTRICO", "LAMP_BAGNO", "Guasto")
	EventBus.guasto_scoperto.emit("ELETTRICO", "LAMP_BAGNO", "Guasto")

	assert_int(MissionManager.get_numero_attive()).is_equal(1)


func test_guasti_diversi_creano_missioni_diverse() -> void:
	EventBus.guasto_scoperto.emit("ELETTRICO", "LAMP_BAGNO", "Guasto 1")
	EventBus.guasto_scoperto.emit("ELETTRICO", "CUCINA_LUCI", "Guasto 2")

	assert_int(MissionManager.get_numero_attive()).is_equal(2)


func test_riparazione_completa_la_missione() -> void:
	EventBus.guasto_scoperto.emit("ELETTRICO", "LAMP_BAGNO", "Guasto 1")
	EventBus.guasto_scoperto.emit("ELETTRICO", "CUCINA_LUCI", "Guasto 2")
	monitor_signals(EventBus, false)

	EventBus.riparazione_completata.emit("ELETTRICO", "LAMP_BAGNO")

	assert_int(MissionManager.get_numero_attive()).is_equal(1)
	assert_int(MissionManager.missioniCompletate.size()).is_equal(1)
	assert_str(MissionManager.missioniCompletate[0]["nodoID"]).is_equal("LAMP_BAGNO")
	await assert_signal(EventBus).is_emitted("mission_update", 1)


func test_ultima_riparazione_compare_per_prima() -> void:
	EventBus.guasto_scoperto.emit("ELETTRICO", "A", "Guasto A")
	EventBus.guasto_scoperto.emit("ELETTRICO", "B", "Guasto B")

	EventBus.riparazione_completata.emit("ELETTRICO", "A")
	EventBus.riparazione_completata.emit("ELETTRICO", "B")

	assert_str(MissionManager.missioniCompletate[0]["nodoID"]).is_equal("B")
	assert_str(MissionManager.missioniCompletate[1]["nodoID"]).is_equal("A")


func test_riparazione_senza_missione_viene_ignorata() -> void:
	EventBus.riparazione_completata.emit("ELETTRICO", "LAMP_CUCINA")

	assert_int(MissionManager.get_numero_attive()).is_equal(0)
	assert_array(MissionManager.missioniCompletate).is_empty()
