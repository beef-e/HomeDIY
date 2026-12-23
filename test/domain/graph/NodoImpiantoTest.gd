extends GdUnitTestSuite

# Test della classe base NodoImpianto: stato iniziale e gestione del trigger.


func test_init_imposta_campi_base() -> void:
	var nodo := NodoImpianto.new("N1", "Nodo di prova", NodoImpianto.TipoNodo.CONTROLLO)

	assert_str(nodo.id).is_equal("N1")
	assert_str(nodo.nome).is_equal("Nodo di prova")
	assert_int(nodo.tipo).is_equal(NodoImpianto.TipoNodo.CONTROLLO)
	assert_bool(nodo.scoperto).is_false()


func test_trigger_chiuso_alla_creazione() -> void:
	var nodo := NodoImpianto.new("N1", "Nodo", NodoImpianto.TipoNodo.CONTROLLO)

	assert_bool(nodo.trigger).is_true()
	assert_bool(nodo.is_on()).is_true()


func test_sorgente_ha_peso_guasto_nullo() -> void:
	var sorgente := NodoImpianto.new("S", "Sorgente", NodoImpianto.TipoNodo.SORGENTE)

	assert_float(sorgente.pesoGuasto).is_equal(0.0)


func test_toggle_inverte_il_trigger() -> void:
	var nodo := NodoImpianto.new("N1", "Nodo", NodoImpianto.TipoNodo.CONTROLLO)

	nodo.toggle()
	assert_bool(nodo.is_on()).is_false()

	nodo.toggle()
	assert_bool(nodo.is_on()).is_true()


func test_nodo_base_non_risulta_mai_funzionante() -> void:
	# is_working() è pensato per essere ridefinito nelle sottoclassi
	var nodo := NodoImpianto.new("N1", "Nodo", NodoImpianto.TipoNodo.TERMINALE)

	assert_bool(nodo.is_working()).is_false()
