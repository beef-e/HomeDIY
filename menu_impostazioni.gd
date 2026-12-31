extends Control

signal chiuso

const RISOLUZIONI: Array[Vector2i] = [
	Vector2i(1280, 720),
	Vector2i(1600, 900),
	Vector2i(1920, 1080),
]

const COLORE_PANNELLO := Color("#FBF8F1")
const COLORE_BOTTONE := Color("#F5ECCD")
const COLORE_BOTTONE_HOVER := Color("#FCD56B")
const COLORE_CHIUDI := Color("#8E3524")
const COLORE_CHIUDI_HOVER := Color("#A8422E")
const COLORE_BORDO := Color("#2B1B12")
const COLORE_TESTO := Color("#2B1B12")

@onready var sfondo: ColorRect = $Sfondo
@onready var pannello: PanelContainer = $Pannello
@onready var titolo: Label = $Pannello/Margine/VBox/Titolo
@onready var separatore: HSeparator = $Pannello/Margine/VBox/Separatore
@onready var label_volume_testo: Label = $Pannello/Margine/VBox/RigaVolume/LabelVolume
@onready var label_valore: Label = $Pannello/Margine/VBox/RigaVolume/LabelValore
@onready var slider_volume: HSlider = $Pannello/Margine/VBox/RigaVolume/SliderVolume
@onready var label_full_testo: Label = $Pannello/Margine/VBox/RigaFullscreen/LabelTesto
@onready var check_fullscreen: CheckButton = $Pannello/Margine/VBox/RigaFullscreen/CheckFullscreen
@onready var label_ris_testo: Label = $Pannello/Margine/VBox/RigaRisoluzione/LabelTesto
@onready var option_risoluzione: OptionButton = $Pannello/Margine/VBox/RigaRisoluzione/OptionRisoluzione
@onready var btn_chiudi: Button = $Pannello/Margine/VBox/BtnChiudi

var _bus_master: int = AudioServer.get_bus_index("Master")


func _ready() -> void:
	_applica_stile()
	check_fullscreen.text = ""
	btn_chiudi.text = "Chiudi"
	slider_volume.min_value = 0
	slider_volume.max_value = 100
	slider_volume.step = 1
	slider_volume.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider_volume.custom_minimum_size = Vector2(200, 24)

	option_risoluzione.clear()
	for i in range(RISOLUZIONI.size()):
		var ris := RISOLUZIONI[i]
		var testo := "%d x %d" % [ris.x, ris.y]
		if ris == Vector2i(1280, 720):
			testo += " (Consigliato)"
		option_risoluzione.add_item(testo)

	_sincronizza_stato_attuale()

	slider_volume.value_changed.connect(_on_volume_cambiato)
	check_fullscreen.toggled.connect(_on_fullscreen_cambiato)
	option_risoluzione.item_selected.connect(_on_risoluzione_selezionata)
	btn_chiudi.pressed.connect(_on_chiudi_pressed)

	btn_chiudi.grab_focus()


func _sincronizza_stato_attuale() -> void:
	var muto := AudioServer.is_bus_mute(_bus_master)
	var vol_db := AudioServer.get_bus_volume_db(_bus_master)
	var vol_lin := 0.0 if muto else clampf(round(db_to_linear(vol_db) * 100.0), 0.0, 100.0)
	slider_volume.value = vol_lin
	label_valore.text = "%d%%" % int(vol_lin)

	if Engine.is_embedded_in_editor():
		check_fullscreen.button_pressed = false
		option_risoluzione.selected = 0
		option_risoluzione.disabled = false
		return

	var modo := DisplayServer.window_get_mode()
	var in_full := (modo == DisplayServer.WINDOW_MODE_FULLSCREEN or modo == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
	check_fullscreen.button_pressed = in_full
	option_risoluzione.disabled = in_full

	var size_attuale := DisplayServer.window_get_size()
	var idx := 0
	for i in range(RISOLUZIONI.size()):
		if RISOLUZIONI[i] == size_attuale:
			idx = i
			break
	option_risoluzione.selected = idx

func _applica_stile() -> void:
	sfondo.color = Color(0.17, 0.11, 0.07, 0.55)

	var stile_pannello := StyleBoxFlat.new()
	stile_pannello.bg_color = COLORE_PANNELLO
	stile_pannello.border_color = COLORE_BORDO
	stile_pannello.set_border_width_all(4)
	stile_pannello.border_width_bottom = 8
	stile_pannello.set_corner_radius_all(0)
	pannello.add_theme_stylebox_override("panel", stile_pannello)

	titolo.add_theme_color_override("font_color", COLORE_BORDO)
	for lbl in [label_volume_testo, label_valore, label_full_testo, label_ris_testo]:
		lbl.add_theme_color_override("font_color", COLORE_TESTO)

	var stile_sep := StyleBoxLine.new()
	stile_sep.color = COLORE_BORDO
	stile_sep.thickness = 3
	separatore.add_theme_stylebox_override("separator", stile_sep)

	var stile_track := StyleBoxFlat.new()
	stile_track.bg_color = Color("#D8CEB8")
	stile_track.border_color = COLORE_BORDO
	stile_track.set_border_width_all(2)
	stile_track.content_margin_top = 5
	stile_track.content_margin_bottom = 5
	slider_volume.add_theme_stylebox_override("slider", stile_track)

	var stile_fill := StyleBoxFlat.new()
	stile_fill.bg_color = COLORE_BOTTONE_HOVER
	stile_fill.border_color = COLORE_BORDO
	stile_fill.set_border_width_all(2)
	slider_volume.add_theme_stylebox_override("grabber_area", stile_fill)
	slider_volume.add_theme_stylebox_override("grabber_area_highlight", stile_fill)

	var opt_norm := _crea_stile_bottone(COLORE_BOTTONE)
	var opt_hov := _crea_stile_bottone(COLORE_BOTTONE_HOVER)
	option_risoluzione.add_theme_stylebox_override("normal", opt_norm)
	option_risoluzione.add_theme_stylebox_override("hover", opt_hov)
	option_risoluzione.add_theme_stylebox_override("pressed", opt_hov)
	option_risoluzione.add_theme_color_override("font_color", COLORE_TESTO)
	option_risoluzione.add_theme_color_override("font_hover_color", COLORE_TESTO)

	var chiudi_norm := _crea_stile_bottone(COLORE_CHIUDI)
	var chiudi_hov := _crea_stile_bottone(COLORE_CHIUDI_HOVER)
	btn_chiudi.add_theme_stylebox_override("normal", chiudi_norm)
	btn_chiudi.add_theme_stylebox_override("hover", chiudi_hov)
	btn_chiudi.add_theme_stylebox_override("pressed", chiudi_hov)
	btn_chiudi.add_theme_color_override("font_color", Color.WHITE)
	btn_chiudi.add_theme_color_override("font_hover_color", Color.WHITE)


func _crea_stile_bottone(colore_sfondo: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = colore_sfondo
	s.border_color = COLORE_BORDO
	s.set_border_width_all(3)
	s.border_width_bottom = 6
	s.set_corner_radius_all(0)
	s.content_margin_left = 12
	s.content_margin_right = 12
	s.content_margin_top = 6
	s.content_margin_bottom = 6
	return s


func _on_volume_cambiato(valore: float) -> void:
	label_valore.text = "%d%%" % int(valore)
	if valore <= 0.0:
		AudioServer.set_bus_mute(_bus_master, true)
	else:
		AudioServer.set_bus_mute(_bus_master, false)
		AudioServer.set_bus_volume_db(_bus_master, linear_to_db(valore / 100.0))


func _on_fullscreen_cambiato(attivo: bool) -> void:
	option_risoluzione.disabled = attivo
	if Engine.is_embedded_in_editor():
		return
	var modo := DisplayServer.WINDOW_MODE_FULLSCREEN if attivo else DisplayServer.WINDOW_MODE_WINDOWED
	DisplayServer.window_set_mode(modo)


func _on_risoluzione_selezionata(indice: int) -> void:
	if check_fullscreen.button_pressed or Engine.is_embedded_in_editor():
		return
	var ris := RISOLUZIONI[indice]
	DisplayServer.window_set_size(ris)
	var schermo := DisplayServer.screen_get_size()
	DisplayServer.window_set_position((schermo - ris) / 2)


func _on_chiudi_pressed() -> void:
	chiuso.emit()
	queue_free()
