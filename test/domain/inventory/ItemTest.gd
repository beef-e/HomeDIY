extends GdUnitTestSuite

# Test della classe Item (oggetti dell'inventario).


func test_init_con_valori_di_default() -> void:
	var item := Item.new("MARTELLO", "Martello", Item.Categoria.ATTREZZO)

	assert_str(item.id).is_equal("MARTELLO")
	assert_str(item.nome).is_equal("Martello")
	assert_int(item.tipo).is_equal(Item.Categoria.ATTREZZO)
	assert_bool(item.infinito).is_false()
	assert_object(item.icona).is_null()


func test_init_oggetto_infinito_con_icona() -> void:
	var icona := PlaceholderTexture2D.new()
	var item := Item.new("VITI", "Viti", Item.Categoria.NUOVO, true, icona)

	assert_bool(item.infinito).is_true()
	assert_object(item.icona).is_same(icona)
