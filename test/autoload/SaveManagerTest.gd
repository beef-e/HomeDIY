extends GdUnitTestSuite

# Test di SaveManager: salvataggio, caricamento e azzeramento della partita.
#
# SaveManager scrive sul salvataggio vero del giocatore (user://savegame.json): prima dei test
# il file viene copiato in COPIA_PATH e alla fine viene rimesso al suo posto.

const COPIA_PATH: String = "user://savegame_copia_test.json"

var dati_originali: Dictionary
var timer_originale: Timer


func before() -> void:
	# una copia già presente viene da un'esecuzione interrotta: è quella il salvataggio vero
	if FileAccess.file_exists(COPIA_PATH):
		return
	if FileAccess.file_exists(SaveManager.SAVE_PATH):
		assert_int(DirAccess.copy_absolute(SaveManager.SAVE_PATH, COPIA_PATH)).is_equal(OK)


func after() -> void:
	_elimina_salvataggio()
	if FileAccess.file_exists(COPIA_PATH):
		DirAccess.rename_absolute(COPIA_PATH, SaveManager.SAVE_PATH)


func before_test() -> void:
	dati_originali = SaveManager.game_data.duplicate(true)
	timer_originale = GuastiManager.timer
	GuastiManager.timer.paused = true
	_elimina_salvataggio()
	SaveManager.game_data = {
		"settings": {"master_volume": 1.0, "colorblind_mode": false},
		"progress": {},
	}
	_ripristina_partita()


func after_test() -> void:
	_elimina_salvataggio()
	SaveManager.game_data = dati_originali
	_ripristina_partita()
	# nuova_partita() può aver aggiunto altri timer
	for figlio: Node in GuastiManager.get_children():
		if figlio is Timer and figlio != timer_originale:
			figlio.free()
	GuastiManager.timer = timer_originale
	GuastiManager.timer.paused = not EventBus.in_partita


func _elimina_salvataggio() -> void:
	if FileAccess.file_exists(SaveManager.SAVE_PATH):
		DirAccess.remove_absolute(SaveManager.SAVE_PATH)


func _ripristina_partita() -> void:
	ImpiantiManager.elettrico = ElettricoBuilder.build()
	ImpiantiManager.idraulico = IdraulicoBuilder.build()
	InventoryManager.inizializzaContenitori()
	InventoryManager.index = 0
	MissionManager.missioniAttive.clear()
	MissionManager.missioniCompletate.clear()


func _scrivi_file(contenuto: String) -> void:
	var file := FileAccess.open(SaveManager.SAVE_PATH, FileAccess.WRITE)
	file.store_string(contenuto)
	file.close()


# Salva, torna a una casa nuova e ricarica dal file, come dopo un riavvio del gioco
func _salva_e_ricarica() -> void:
	assert_bool(SaveManager.salva_partita()).is_true()
	SaveManager.game_data["progress"] = {}
	_ripristina_partita()
	SaveManager.load_game()
	assert_bool(SaveManager.carica_partita()).is_true()


func _elettrico(id: String) -> NodoElettrico:
	return ImpiantiManager.elettrico.ricercaNodo(id) as NodoElettrico


func _idraulico(id: String) -> NodoIdraulico:
	return ImpiantiManager.idraulico.ricercaNodo(id) as NodoIdraulico


# --- Presenza del salvataggio ---

func test_senza_progressi_non_c_e_salvataggio() -> void:
	assert_bool(SaveManager.ha_salvataggio()).is_false()
	assert_bool(SaveManager.carica_partita()).is_false()


func test_dopo_il_salvataggio_ha_salvataggio_e_vero() -> void:
	assert_bool(SaveManager.salva_partita()).is_true()

	assert_bool(SaveManager.ha_salvataggio()).is_true()
	assert_bool(FileAccess.file_exists(SaveManager.SAVE_PATH)).is_true()


func test_il_file_e_un_json_valido() -> void:
	SaveManager.salva_partita()

	var contenuto: Variant = JSON.parse_string(FileAccess.get_file_as_string(SaveManager.SAVE_PATH))

	assert_bool(contenuto is Dictionary).is_true()
	assert_array(contenuto.keys()).contains(["settings", "progress"])
	assert_array(contenuto["progress"].keys()).contains(["elettrico", "idraulico", "inventario", "contenitori", "missioni"])


# --- Salvataggio e caricamento ---

func test_ricarica_l_impianto_elettrico() -> void:
	_elettrico("LAMP_BAGNO").condizione = NodoElettrico.Status.ROTTO
	_elettrico("LAMP_BAGNO").scoperto = true
	_elettrico("LAMP_CUCINA").condizione = NodoElettrico.Status.ASSENTE
	_elettrico("MAGN_PRESE").trigger = false

	_salva_e_ricarica()

	assert_int(_elettrico("LAMP_BAGNO").condizione).is_equal(NodoElettrico.Status.ROTTO)
	assert_bool(_elettrico("LAMP_BAGNO").scoperto).is_true()
	assert_int(_elettrico("LAMP_CUCINA").condizione).is_equal(NodoElettrico.Status.ASSENTE)
	assert_int(_elettrico("LAMP_SGABUZZINO").condizione).is_equal(NodoElettrico.Status.SANO)
	assert_bool(_elettrico("MAGN_PRESE").is_on()).is_false()
	# la tensione non è salvata: viene ricalcolata al caricamento
	assert_bool(_elettrico("FRIGO").tensione).is_false()


func test_ricarica_l_impianto_idraulico() -> void:
	_idraulico("LAVABO").statoGuarnizione = NodoIdraulico.Guarnizione.PERDITA
	_idraulico("LAVABO").scoperto = true
	_idraulico("LAVELLO").statoGuarnizione = NodoIdraulico.Guarnizione.OTTURATO
	_idraulico("CHIAVE_GENERALE").trigger = false

	_salva_e_ricarica()

	assert_int(_idraulico("LAVABO").statoGuarnizione).is_equal(NodoIdraulico.Guarnizione.PERDITA)
	assert_bool(_idraulico("LAVABO").scoperto).is_true()
	assert_int(_idraulico("LAVELLO").statoGuarnizione).is_equal(NodoIdraulico.Guarnizione.OTTURATO)
	assert_bool(_idraulico("CHIAVE_GENERALE").is_on()).is_false()
	assert_bool(_idraulico("LAVABO").haAcqua()).is_false()


func test_ricarica_la_pressione_della_sorgente() -> void:
	_idraulico("CHIAVE_GENERALE").cambiaPressioneDelta(1)

	_salva_e_ricarica()

	assert_int(_idraulico("CHIAVE_GENERALE").statoPressione).is_equal(NodoIdraulico.Pressione.MEDIO_ALTA)
	assert_int(_idraulico("LAVABO").statoPressione).is_equal(NodoIdraulico.Pressione.MEDIO_ALTA)


func test_ricarica_l_inventario_e_lo_slot_selezionato() -> void:
	InventoryManager.aggiungiItem(Item.new("MARTELLO", "Martello", Item.Categoria.ATTREZZO))
	InventoryManager.aggiungiItem(Item.new("GUARNIZIONI", "Guarnizioni per tubi", Item.Categoria.NUOVO, true))
	InventoryManager.aggiungiItem(Item.new("LAMPADINA_ROTTA", "Lampadina rotta", Item.Categoria.USATO))
	InventoryManager.selezionaSlot(1)

	_salva_e_ricarica()

	assert_int(InventoryManager.inventory.size()).is_equal(3)
	assert_int(InventoryManager.index).is_equal(1)
	var item: Item = InventoryManager.getSelectedItem()
	assert_str(item.id).is_equal("GUARNIZIONI")
	assert_str(item.nome).is_equal("Guarnizioni per tubi")
	assert_int(item.tipo).is_equal(Item.Categoria.NUOVO)
	assert_bool(item.infinito).is_true()


func test_ricarica_un_inventario_vuoto() -> void:
	_salva_e_ricarica()

	assert_array(InventoryManager.inventory).is_empty()
	assert_int(InventoryManager.index).is_equal(0)
	assert_object(InventoryManager.getSelectedItem()).is_null()


func test_ricarica_i_contenitori() -> void:
	var cassetta: Array = InventoryManager.getOggettiContenitore("cassetta_attrezzi")
	var quantita: int = cassetta.size()
	var preso: Item = cassetta.pop_front()

	_salva_e_ricarica()

	var ricaricata: Array = InventoryManager.getOggettiContenitore("cassetta_attrezzi")
	assert_int(ricaricata.size()).is_equal(quantita - 1)
	assert_array(ricaricata.map(func(i: Item) -> String: return i.id)).not_contains([preso.id])


func test_ricarica_le_missioni() -> void:
	EventBus.guasto_scoperto.emit("ELETTRICO", "LAMP_BAGNO", "Guasto 1")
	EventBus.guasto_scoperto.emit("IDRAULICO", "LAVABO", "Guasto 2")
	EventBus.riparazione_completata.emit("ELETTRICO", "LAMP_BAGNO")

	_salva_e_ricarica()

	assert_int(MissionManager.get_numero_attive()).is_equal(1)
	assert_str(MissionManager.missioniAttive["LAVABO"]["descrizione"]).is_equal("Guasto 2")
	assert_int(MissionManager.missioniCompletate.size()).is_equal(1)
	assert_str(MissionManager.missioniCompletate[0]["nodoID"]).is_equal("LAMP_BAGNO")


func test_missione_ricaricata_si_puo_completare() -> void:
	EventBus.guasto_scoperto.emit("IDRAULICO", "LAVABO", "Guasto")
	_salva_e_ricarica()

	EventBus.riparazione_completata.emit("IDRAULICO", "LAVABO")

	assert_int(MissionManager.get_numero_attive()).is_equal(0)
	assert_int(MissionManager.missioniCompletate.size()).is_equal(1)


# --- File mancante o non valido ---

func test_file_mancante_lascia_i_valori_predefiniti() -> void:
	SaveManager.load_game()

	assert_bool(SaveManager.ha_salvataggio()).is_false()
	assert_float(SaveManager.game_data["settings"]["master_volume"]).is_equal(1.0)


func test_file_non_valido_lascia_i_valori_predefiniti() -> void:
	for contenuto: String in ["", "{rotto", "[1, 2, 3]", "{\"progress\": 5, \"settings\": null}"]:
		_scrivi_file(contenuto)

		SaveManager.load_game()

		assert_bool(SaveManager.ha_salvataggio()).override_failure_message("Contenuto accettato: %s" % contenuto).is_false()
		assert_float(SaveManager.game_data["settings"]["master_volume"]).is_equal(1.0)


func test_nodi_sconosciuti_nel_file_vengono_ignorati() -> void:
	SaveManager.game_data["progress"] = {
		"elettrico": {"FANTASMA": {"trigger": false}, "INT_CUCINA": {"trigger": false}},
		"idraulico": {"FANTASMA": {"guarnizione": 1}},
	}

	assert_bool(SaveManager.carica_partita()).is_true()
	assert_bool(_elettrico("INT_CUCINA").is_on()).is_false()


func test_impostazioni_parziali_mantengono_le_altre() -> void:
	_scrivi_file("{\"settings\": {\"master_volume\": 0.5}}")

	SaveManager.load_game()

	assert_float(SaveManager.game_data["settings"]["master_volume"]).is_equal(0.5)
	assert_bool(SaveManager.game_data["settings"]["colorblind_mode"]).is_false()


# --- Nuova partita ---

func test_nuova_partita_azzera_i_progressi() -> void:
	_elettrico("LAMP_BAGNO").condizione = NodoElettrico.Status.ROTTO
	_idraulico("LAVABO").statoGuarnizione = NodoIdraulico.Guarnizione.PERDITA
	InventoryManager.aggiungiItem(Item.new("MARTELLO", "Martello", Item.Categoria.ATTREZZO))
	EventBus.guasto_scoperto.emit("ELETTRICO", "LAMP_BAGNO", "Guasto 1")
	EventBus.guasto_scoperto.emit("IDRAULICO", "LAVABO", "Guasto 2")
	EventBus.riparazione_completata.emit("ELETTRICO", "LAMP_BAGNO")
	SaveManager.salva_partita()

	SaveManager.nuova_partita()

	assert_int(GuastiManager.contaGuasti()).is_equal(0)
	assert_array(InventoryManager.inventory).is_empty()
	assert_int(MissionManager.get_numero_attive()).is_equal(0)
	assert_array(MissionManager.missioniCompletate).is_empty()
	assert_bool(SaveManager.ha_salvataggio()).is_false()
	# anche il file su disco non contiene più progressi
	SaveManager.load_game()
	assert_bool(SaveManager.ha_salvataggio()).is_false()


func test_nuova_partita_conserva_le_impostazioni() -> void:
	SaveManager.game_data["settings"]["master_volume"] = 0.3
	SaveManager.salva_partita()

	SaveManager.nuova_partita()
	SaveManager.game_data["settings"]["master_volume"] = 1.0
	SaveManager.load_game()

	assert_float(SaveManager.game_data["settings"]["master_volume"]).is_equal_approx(0.3, 0.001)


func test_nuova_partita_non_aggiunge_altri_timer_dei_guasti() -> void:
	SaveManager.nuova_partita()
	SaveManager.nuova_partita()

	var timer_attivi: Array = GuastiManager.get_children().filter(
		func(n: Node) -> bool: return n is Timer and not n.is_queued_for_deletion())
	assert_int(timer_attivi.size()).override_failure_message(
		"Ogni nuova partita aggiunge un timer: ce ne sono %d e i guasti arrivano più spesso" % timer_attivi.size()).is_equal(1)


# --- Pulsanti del menu iniziale ---

func _menu() -> Control:
	var menu: Control = auto_free(load("res://src/ui/menus/menu_iniziale.tscn").instantiate())
	# percorso inesistente: il test non deve cambiare davvero scena
	menu.scenaGioco = "res://scena_inesistente.tscn"
	add_child(menu)
	return menu


func test_riprendi_e_attivo_solo_con_un_salvataggio() -> void:
	assert_bool(_menu().btnRiprendi.disabled).is_true()

	SaveManager.salva_partita()

	assert_bool(_menu().btnRiprendi.disabled).is_false()


func test_riprendi_partita_conserva_i_progressi() -> void:
	_elettrico("LAMP_BAGNO").condizione = NodoElettrico.Status.ROTTO
	SaveManager.salva_partita()
	var menu := _menu()

	menu._onRiprendiPartitaPressed()

	assert_int(_elettrico("LAMP_BAGNO").condizione).override_failure_message(
		"Riprendi partita ha azzerato l'impianto salvato").is_equal(NodoElettrico.Status.ROTTO)
	assert_bool(SaveManager.ha_salvataggio()).override_failure_message(
		"Riprendi partita ha cancellato il salvataggio").is_true()


func test_nuova_partita_dal_menu_azzera_i_progressi() -> void:
	_elettrico("LAMP_BAGNO").condizione = NodoElettrico.Status.ROTTO
	SaveManager.salva_partita()
	var menu := _menu()

	menu._onNuovaPartitaPressed()

	assert_int(_elettrico("LAMP_BAGNO").condizione).is_equal(NodoElettrico.Status.SANO)
	assert_bool(SaveManager.ha_salvataggio()).is_false()
