extends GdUnitTestSuite

# Test di Manuale: contenuto delle schede e navigazione tra le pagine.

const SCENA: PackedScene = preload("res://src/ui/overlays/Manuale.tscn")

var manuale: BaseOverlay


func before_test() -> void:
	OverlayManager.apriOverlay(SCENA)
	manuale = OverlayManager.getFirstScene()
	manuale._mostra_pagina(0)


func after_test() -> void:
	OverlayManager.closeAll()


func test_ogni_scheda_ha_id_unico_titolo_e_testo() -> void:
	var visti: Array[String] = []
	for pagina: PaginaManuale in manuale.pagine:
		assert_str(pagina.id).is_not_empty()
		assert_array(visti).override_failure_message("Id ripetuto: %s" % pagina.id).not_contains([pagina.id])
		assert_str(pagina.titolo).override_failure_message("%s senza titolo" % pagina.id).is_not_empty()
		assert_str(pagina.leftText + pagina.rightText).override_failure_message("%s senza testo" % pagina.id).is_not_empty()
		visti.append(pagina.id)


func test_tutte_le_schede_su_disco_sono_nel_manuale() -> void:
	var nel_manuale: Array = manuale.pagine.map(func(p: PaginaManuale) -> String: return p.resource_path)
	for cartella: String in DirAccess.get_directories_at("res://data/manuale"):
		for nome: String in ResourceLoader.list_directory("res://data/manuale/" + cartella):
			if nome.ends_with(".tres"):
				var percorso: String = "res://data/manuale/%s/%s" % [cartella, nome]
				assert_array(nel_manuale).override_failure_message("Scheda non inserita: %s" % percorso).contains([percorso])


func test_schede_ordinate_per_categoria() -> void:
	for i: int in range(1, manuale.pagine.size()):
		assert_int(manuale.pagine[i].categoria).is_greater_equal(manuale.pagine[i - 1].categoria)


func test_pagina_successiva_e_precedente() -> void:
	manuale._cambia_pagina(1)
	assert_int(manuale.currentIndex).is_equal(1)
	assert_str(manuale.titolo_sx.text).is_equal(manuale.pagine[1].leftTitle)

	manuale._cambia_pagina(-1)
	assert_int(manuale.currentIndex).is_equal(0)


func test_non_si_esce_dai_limiti() -> void:
	manuale._cambia_pagina(-1)
	assert_int(manuale.currentIndex).is_equal(0)
	assert_bool(manuale.button_precedente.disabled).is_true()

	manuale._cambia_pagina(1000)
	assert_int(manuale.currentIndex).is_equal(manuale.pagine.size() - 1)
	assert_bool(manuale.button_successivo.disabled).is_true()


func test_segnalibro_apre_la_prima_scheda_della_categoria() -> void:
	manuale._vai_a_categoria(PaginaManuale.Categoria.IDRAULICO)

	assert_int(manuale.pagine[manuale.currentIndex].categoria).is_equal(PaginaManuale.Categoria.IDRAULICO)
	assert_int(manuale.pagine[manuale.currentIndex - 1].categoria).is_less(PaginaManuale.Categoria.IDRAULICO)


func test_apertura_su_una_scheda_precisa() -> void:
	var ultima: PaginaManuale = manuale.pagine.back()

	manuale.inizializza({"pagina_id": ultima.id})

	assert_int(manuale.currentIndex).is_equal(manuale.pagine.size() - 1)


func test_id_sconosciuto_non_cambia_pagina() -> void:
	assert_bool(manuale._vai_a_pagina_id("inesistente")).is_false()
	assert_int(manuale.currentIndex).is_equal(0)
