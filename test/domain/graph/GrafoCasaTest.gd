extends GdUnitTestSuite

# Test di GrafoCasa: mappa delle stanze e collegamenti per la navigazione.


func test_ogni_stanza_ha_due_destinazioni() -> void:
	# La UI di navigazione usa sempre destinazioni[0] e destinazioni[1]
	for stanza: String in GrafoCasa.COLLEGAMENTI:
		assert_array(GrafoCasa.get_destinazioni(stanza)).override_failure_message("%s deve avere 2 destinazioni" % stanza).has_size(2)


func test_collegamenti_sono_bidirezionali() -> void:
	for stanza: String in GrafoCasa.COLLEGAMENTI:
		for destinazione: String in GrafoCasa.get_destinazioni(stanza):
			assert_array(GrafoCasa.get_destinazioni(destinazione)) \
				.override_failure_message("Manca il collegamento di ritorno %s -> %s" % [destinazione, stanza]) \
				.contains([stanza])


func test_ogni_destinazione_ha_scena_e_nome() -> void:
	for stanza: String in GrafoCasa.COLLEGAMENTI:
		for destinazione: String in GrafoCasa.get_destinazioni(stanza):
			assert_bool(GrafoCasa.SCENE_STANZE.has(destinazione)).override_failure_message("Nessuna scena per %s" % destinazione).is_true()
			assert_bool(GrafoCasa.NOMI_STANZE.has(destinazione)).override_failure_message("Nessun nome per %s" % destinazione).is_true()


func test_scene_delle_stanze_implementate_esistono() -> void:
	for stanza: String in ["cucina", "bagno", "sgabuzzino"]:
		var percorso: String = GrafoCasa.get_percorso_scena(stanza)
		assert_bool(ResourceLoader.exists(percorso)).override_failure_message("Scena mancante: %s" % percorso).is_true()


func test_scena_camera_esiste(do_skip := true, skip_reason := "Camera da letto non ancora implementata") -> void:
	assert_bool(ResourceLoader.exists(GrafoCasa.get_percorso_scena("camera"))).is_true()


func test_stanza_sconosciuta() -> void:
	assert_array(GrafoCasa.get_destinazioni("soffitta")).is_empty()
	assert_str(GrafoCasa.get_percorso_scena("soffitta")).is_empty()
