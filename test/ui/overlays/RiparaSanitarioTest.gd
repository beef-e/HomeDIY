extends GdUnitTestSuite

# Test di RiparaSanitario: minigioco dello sturalavandini su lavabo, lavello, vasca e bidet.

const SCENA: PackedScene = preload("res://src/ui/overlays/Sanitario.tscn")
const SANITARI: Array[String] = ["LAVABO", "LAVELLO", "VASCA", "BIDET"]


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


func _nodo(id: String) -> NodoIdraulico:
	return ImpiantiManager.idraulico.ricercaNodo(id) as NodoIdraulico


func _apri_otturato(id: String) -> BaseOverlay:
	_nodo(id).statoGuarnizione = NodoIdraulico.Guarnizione.OTTURATO
	OverlayManager.apriOverlay(SCENA, {"nodo_id": id})
	return OverlayManager.getFirstScene()


func _impugna(id: String) -> void:
	InventoryManager.aggiungiItem(Item.new(id, id, Item.Categoria.ATTREZZO))


func _premi(vista: BaseOverlay, tasto: Key) -> void:
	var evento := InputEventKey.new()
	evento.keycode = tasto
	evento.pressed = true
	vista._unhandled_input(evento)


func test_ogni_sanitario_ha_nodo_e_immagini() -> void:
	for id: String in SANITARI:
		var vista := _apri_otturato(id)
		var asset: AssetSanitario = vista.trovaAsset(id)
		assert_object(asset).override_failure_message("Manca la risorsa di %s" % id).is_not_null()
		for stato: String in ["OTTURATO", "VUOTO", "UP", "DOWN"]:
			assert_object(asset.getTexture(stato)).override_failure_message("%s senza immagine %s" % [id, stato]).is_not_null()
		OverlayManager.closeAll()


func test_sanitario_sano_appare_vuoto() -> void:
	OverlayManager.apriOverlay(SCENA, {"nodo_id": "LAVABO"})

	assert_str(OverlayManager.getFirstScene().currentState).is_equal("VUOTO")


func test_senza_sturalavandini_non_si_inizia() -> void:
	var vista := _apri_otturato("LAVABO")
	vista._on_button_info_pressed()
	assert_str(vista.currentState).is_equal("OTTURATO")

	_impugna("MARTELLO")
	vista._on_button_info_pressed()
	assert_str(vista.currentState).is_equal("OTTURATO")


func test_con_lo_sturalavandini_si_inizia() -> void:
	var vista := _apri_otturato("LAVABO")
	_impugna("STURALAVANDINI")

	vista._on_button_info_pressed()

	assert_str(vista.currentState).is_equal("UP")
	assert_int(vista.sturateNum).is_between(vista.MIN_STURATE, vista.MAX_STURATE)


func test_conta_solo_l_alternanza_delle_frecce() -> void:
	var vista := _apri_otturato("LAVABO")
	_impugna("STURALAVANDINI")
	vista._on_button_info_pressed()

	_premi(vista, KEY_UP)
	assert_int(vista.sturateFatte).is_equal(0)

	_premi(vista, KEY_DOWN)
	_premi(vista, KEY_DOWN)
	assert_int(vista.sturateFatte).is_equal(1)
	assert_str(vista.currentState).is_equal("DOWN")


func test_numero_giusto_di_sturate_ripara() -> void:
	var vista := _apri_otturato("LAVABO")
	ImpiantiManager.scopriGuasto(_nodo("LAVABO"))
	_impugna("STURALAVANDINI")
	vista._on_button_info_pressed()
	var necessarie: int = vista.sturateNum

	for i: int in range(necessarie):
		assert_int(_nodo("LAVABO").statoGuarnizione).is_equal(NodoIdraulico.Guarnizione.OTTURATO)
		_premi(vista, KEY_DOWN if i % 2 == 0 else KEY_UP)

	assert_int(_nodo("LAVABO").statoGuarnizione).is_equal(NodoIdraulico.Guarnizione.INTEGRA)
	assert_str(vista.currentState).is_equal("VUOTO")
	assert_int(MissionManager.missioniCompletate.size()).is_equal(1)
