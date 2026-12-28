extends BaseOverlay

static var _lastPageID: String = ""

@export var pagine: Array[PaginaManuale] = []

@onready var label_categoria: Label = $Centratore/AreaLibro/MarginiLibro/Contenuto/HeaderIndice/LabelCategoria
@onready var button_chiudi: Button = $buttonChiudi
@onready var titolo_sx: Label = $Centratore/AreaLibro/MarginiLibro/Contenuto/DoppiaPagina/PaginaSinistra/MarginSx/VBoxSx/TitoloSx
@onready var testo_sx: RichTextLabel = $Centratore/AreaLibro/MarginiLibro/Contenuto/DoppiaPagina/PaginaSinistra/MarginSx/VBoxSx/TestoSx
@onready var immagine_sx: TextureRect = $Centratore/AreaLibro/MarginiLibro/Contenuto/DoppiaPagina/PaginaSinistra/MarginSx/VBoxSx/ImmagineSx
@onready var didascalia_sx: Label = $Centratore/AreaLibro/MarginiLibro/Contenuto/DoppiaPagina/PaginaSinistra/MarginSx/VBoxSx/DidascaliaSx
@onready var titolo_dx: Label = $Centratore/AreaLibro/MarginiLibro/Contenuto/DoppiaPagina/PaginaDestra/MarginDx/VBoxDx/TitoloDx
@onready var testo_dx: RichTextLabel = $Centratore/AreaLibro/MarginiLibro/Contenuto/DoppiaPagina/PaginaDestra/MarginDx/VBoxDx/TestoDx
@onready var immagine_dx: TextureRect = $Centratore/AreaLibro/MarginiLibro/Contenuto/DoppiaPagina/PaginaDestra/MarginDx/VBoxDx/ImmagineDx
@onready var didascalia_dx: Label = $Centratore/AreaLibro/MarginiLibro/Contenuto/DoppiaPagina/PaginaDestra/MarginDx/VBoxDx/DidascaliaDx
@onready var link_approfondimento: LinkButton = $Centratore/AreaLibro/MarginiLibro/Contenuto/DoppiaPagina/PaginaDestra/LinkApprofondimento
@onready var button_precedente: Button = $HeaderNavigazione/buttonPrecedente
@onready var label_contatore: Label = $HeaderNavigazione/LabelContatore
@onready var button_successivo: Button = $HeaderNavigazione/buttonSuccessivo
@onready var segnalibri_container: VBoxContainer = $Centratore/AreaLibro/SegnalibriContainer

var currentIndex: int = 0
var bottoniSegnalibri: Dictionary = {}

func _ready() -> void:
	button_precedente.pressed.connect(_cambia_pagina.bind(-1))
	button_successivo.pressed.connect(_cambia_pagina.bind(1))
	
	EventBus.play_sfx.emit("book_open") #Sfx
	
	if pagine.is_empty():
		push_warning("Manuale: nessuna pagina assegnata nell'Inspector.")
		return
	
	pagine.sort_custom(func(a: PaginaManuale, b: PaginaManuale) -> bool:
		if a.categoria != b.categoria: return a.categoria < b.categoria
		if a.ordine != b.ordine: return a.ordine < b.ordine
		return a.titolo < b.titolo
	)
	
	_costruisci_segnalibri()
	if not _vai_a_pagina_id(_lastPageID):
		_mostra_pagina(0)

func inizializza(dati: Dictionary) -> void:
	if pagine.is_empty():
		return
	if dati.has("pagina_id"):
		_vai_a_pagina_id(str(dati["pagina_id"]))
	elif dati.has("categoria"):
		_vai_a_categoria(dati["categoria"] as PaginaManuale.Categoria)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_LEFT:
			_cambia_pagina(-1)
			get_viewport().set_input_as_handled()
		elif event.keycode == KEY_RIGHT:
			_cambia_pagina(1)
			get_viewport().set_input_as_handled()

func _costruisci_segnalibri() -> void:
	for pagina: PaginaManuale in pagine:
		if bottoniSegnalibri.has(pagina.categoria):
			continue
		var btn := Button.new()
		btn.text = PaginaManuale.get_nome_categoria(pagina.categoria)
		btn.custom_minimum_size = Vector2(114, 42)
		btn.focus_mode = Control.FOCUS_NONE
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.pressed.connect(_vai_a_categoria.bind(pagina.categoria))
		segnalibri_container.add_child(btn)
		bottoniSegnalibri[pagina.categoria] = btn

func _mostra_pagina(indice: int) -> void:
	if pagine.is_empty():
		return
	currentIndex = clampi(indice, 0, pagine.size() - 1)
	var p: PaginaManuale = pagine[currentIndex]
	if not p.id.is_empty():
		_lastPageID = p.id
	
	label_categoria.text = "%s — %s" % [PaginaManuale.get_nome_categoria(p.categoria), p.titolo]
	
	titolo_sx.text = p.leftTitle
	testo_sx.text = p.leftText
	testo_sx.scroll_to_line(0)
	_aggiorna_immagine(immagine_sx, didascalia_sx, p.leftImage, p.leftCaption)
	
	titolo_dx.text = p.rightTitle
	testo_dx.text = p.rightText
	testo_dx.scroll_to_line(0)
	_aggiorna_immagine(immagine_dx, didascalia_dx, p.rightImage, p.rightCaption)
	
	var url: String = p.url.strip_edges()
	link_approfondimento.visible = url.begins_with("https://") or url.begins_with("http://")
	if link_approfondimento.visible:
		link_approfondimento.text = p.label
		link_approfondimento.uri = url
		link_approfondimento.tooltip_text = "Apre nel browser: " + url
	
	label_contatore.text = "%d / %d" % [currentIndex + 1, pagine.size()]
	button_precedente.disabled = currentIndex == 0
	button_successivo.disabled = currentIndex == pagine.size() - 1
	
	for cat: int in bottoniSegnalibri:
		bottoniSegnalibri[cat].self_modulate = Color(1.0, 0.84, 0.36) if cat == p.categoria else Color(0.84, 0.80, 0.74, 0.90)

func _aggiorna_immagine(rect: TextureRect, didascalia: Label, tex: Texture2D, testo: String) -> void:
	rect.texture = tex
	rect.visible = tex != null
	didascalia.text = testo
	didascalia.visible = tex != null and not testo.is_empty()

func _cambia_pagina(delta: int) -> void:
	var nuovo_indice: int = clampi(currentIndex + delta, 0, pagine.size() - 1)
	if nuovo_indice != currentIndex:
		EventBus.play_sfx.emit("book_turn") #Sfx
		_mostra_pagina(nuovo_indice)
	
func _vai_a_categoria(cat: PaginaManuale.Categoria) -> void:
	for i: int in range(pagine.size()):
		if pagine[i].categoria == cat:
			_mostra_pagina(i)
			return

func _vai_a_pagina_id(pagina_id: String) -> bool:
	if pagina_id.is_empty():
		return false
	for i: int in range(pagine.size()):
		if pagine[i].id == pagina_id:
			_mostra_pagina(i)
			return true
	return false

func _on_button_chiudi_pressed() -> void:
	EventBus.play_sfx.emit("book_close") #Sfx
	chiudi()
