extends GdUnitTestSuite

# Test di InventoryManager: inventario del giocatore e contenitori (cassetta attrezzi, cassettiera).


func before_test() -> void:
	_svuota_inventario()
	InventoryManager.inizializzaContenitori()


func after_test() -> void:
	_svuota_inventario()
	InventoryManager.inizializzaContenitori()


func _svuota_inventario() -> void:
	InventoryManager.inventory.clear()
	InventoryManager.index = 0


func _item(id: String) -> Item:
	return Item.new(id, "Oggetto " + id, Item.Categoria.ATTREZZO)


func _riempi(quantita: int) -> void:
	for i: int in range(quantita):
		InventoryManager.aggiungiItem(_item("ITEM_%d" % i))


# --- Aggiunta ---

func test_aggiungi_item_seleziona_l_ultimo_aggiunto() -> void:
	var martello := _item("MARTELLO")
	var trapano := _item("TRAPANO")

	assert_bool(InventoryManager.aggiungiItem(martello)).is_true()
	assert_bool(InventoryManager.aggiungiItem(trapano)).is_true()

	assert_int(InventoryManager.inventory.size()).is_equal(2)
	assert_object(InventoryManager.getSelectedItem()).is_same(trapano)


func test_aggiungi_item_notifica_l_hud() -> void:
	monitor_signals(EventBus, false)

	InventoryManager.aggiungiItem(_item("MARTELLO"))

	await assert_signal(EventBus).is_emitted("inventory_updated", any(), any())


func test_inventario_pieno_rifiuta_nuovi_oggetti() -> void:
	_riempi(InventoryManager.MAX_SLOTS)
	monitor_signals(EventBus, false)

	var aggiunto: bool = InventoryManager.aggiungiItem(Item.new("EXTRA", "Oggetto extra", Item.Categoria.NUOVO))

	assert_bool(aggiunto).is_false()
	assert_int(InventoryManager.inventory.size()).is_equal(InventoryManager.MAX_SLOTS)
	await assert_signal(EventBus).is_emitted("inventory_full", "Oggetto extra")


# --- Selezione ---

func test_nessun_oggetto_selezionato_se_vuoto() -> void:
	assert_object(InventoryManager.getSelectedItem()).is_null()


func test_seleziona_slot_valido() -> void:
	_riempi(3)

	InventoryManager.selezionaSlot(0)

	assert_str(InventoryManager.getSelectedItem().id).is_equal("ITEM_0")


func test_seleziona_slot_fuori_range_viene_ignorato() -> void:
	_riempi(3)
	InventoryManager.selezionaSlot(1)

	InventoryManager.selezionaSlot(3)
	InventoryManager.selezionaSlot(-1)

	assert_int(InventoryManager.index).is_equal(1)


# --- Rimozione ---

func test_consuma_item_rimuove_l_oggetto_selezionato() -> void:
	_riempi(3)
	InventoryManager.selezionaSlot(1)

	var consumato: Item = InventoryManager.consumaItem()

	assert_str(consumato.id).is_equal("ITEM_1")
	assert_int(InventoryManager.inventory.size()).is_equal(2)
	assert_array(InventoryManager.inventory.map(func(i: Item) -> String: return i.id)).contains_exactly(["ITEM_0", "ITEM_2"])


func test_consuma_item_su_inventario_vuoto() -> void:
	assert_object(InventoryManager.consumaItem()).is_null()


func test_rimuovi_item_mantiene_l_indice_valido() -> void:
	_riempi(2)
	InventoryManager.selezionaSlot(1)

	assert_bool(InventoryManager.rimuoviItem("ITEM_1")).is_true()

	assert_int(InventoryManager.index).is_equal(0)
	assert_str(InventoryManager.getSelectedItem().id).is_equal("ITEM_0")


func test_rimuovi_ultimo_item_svuota_l_inventario() -> void:
	_riempi(1)

	InventoryManager.rimuoviItem("ITEM_0")

	assert_array(InventoryManager.inventory).is_empty()
	assert_int(InventoryManager.index).is_equal(0)
	assert_object(InventoryManager.getSelectedItem()).is_null()


# --- Contenitori ---

func test_contenitori_iniziali() -> void:
	var attrezzi: Array = InventoryManager.getOggettiContenitore("cassetta_attrezzi")
	var cassettiera: Array = InventoryManager.getOggettiContenitore("cassettiera")
	var id_attrezzi: Array = attrezzi.map(func(i: Item) -> String: return i.id)
	var id_cassettiera: Array = cassettiera.map(func(i: Item) -> String: return i.id)

	# oggetti necessari per completare le riparazioni previste
	assert_array(id_attrezzi).contains(["CACCIAVITE_CROCE"])
	assert_array(id_cassettiera).contains(["NASTRO_ISOLANTE", "LAMPADINA_SPECCHIO_NUOVA"])


func test_ricambi_della_cassettiera_sono_infiniti() -> void:
	for item: Item in InventoryManager.getOggettiContenitore("cassettiera"):
		if item.tipo == Item.Categoria.NUOVO:
			assert_bool(item.infinito).override_failure_message("%s dovrebbe essere infinito" % item.id).is_true()

