extends Control

signal chiuso

const COLORE_PANNELLO := Color("#FBF8F1")
const COLORE_CHIUDI := Color("#8E3524")
const COLORE_CHIUDI_HOVER := Color("#A8422E")
const COLORE_BORDO := Color("#2B1B12")

@onready var sfondo: ColorRect = $Sfondo
@onready var pannello: PanelContainer = $Pannello
@onready var titolo: Label = $Pannello/Margine/VBox/Titolo
@onready var separatore: HSeparator = $Pannello/Margine/VBox/Separatore
@onready var testo_crediti: RichTextLabel = $Pannello/Margine/VBox/TestoCrediti
@onready var btn_chiudi: Button = $Pannello/Margine/VBox/BtnChiudi


func _ready() -> void:
	_applica_stile()

	testo_crediti.bbcode_enabled = true
	testo_crediti.fit_content = false
	testo_crediti.text = """[center]
[b]HomeDIY[/b]
Progetto di Ingegneria del Software
Politecnico di Bari

[b]Sviluppo[/b]
Giammaria Biffi
Ilario Pio D’Amore
Lorenzo Martinelli
Alberto Ranieri

[b]Motore di gioco[/b]
Godot Engine 4

[b]Grafica & Audio[/b]
Asset originali HomeDIY
[/center]"""

	btn_chiudi.pressed.connect(_on_chiudi_pressed)
	btn_chiudi.grab_focus()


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
	testo_crediti.add_theme_color_override("default_color", COLORE_BORDO)

	var stile_sep := StyleBoxLine.new()
	stile_sep.color = COLORE_BORDO
	stile_sep.thickness = 3
	separatore.add_theme_stylebox_override("separator", stile_sep)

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


func _on_chiudi_pressed() -> void:
	chiuso.emit()
	queue_free()
