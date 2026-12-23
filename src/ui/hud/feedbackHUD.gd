extends CanvasLayer

@onready var banner: PanelContainer = $Control/Banner
@onready var messaggio: Label = $Control/Banner/Messaggio

var _fade_tween: Tween
var bannerStyle: StyleBoxFlat

const COLORE_SFONDO_ERRORE := Color(0.28, 0.08, 0.08, 0.92)
const COLORE_BORDO_ERRORE := Color(0.95, 0.35, 0.30, 1.0)

const COLORE_SFONDO_OK := Color(0.08, 0.24, 0.12, 0.92)
const COLORE_BORDO_OK := Color(0.35, 0.85, 0.45, 1.0)

func _ready() -> void:
	bannerStyle = StyleBoxFlat.new()
	bannerStyle.set_border_width_all(2)
	bannerStyle.set_corner_radius_all(8)
	bannerStyle.content_margin_left = 18.0
	bannerStyle.content_margin_right = 18.0
	bannerStyle.content_margin_top = 10.0
	bannerStyle.content_margin_bottom = 10.0
	banner.add_theme_stylebox_override("panel", bannerStyle)
	
	banner.visible = false
	banner.modulate.a = 0.0
	
	EventBus.feedback_azione.connect(showFeedback)
	EventBus.guasto_scoperto.connect(showDamage)
	EventBus.inventory_full.connect(showInventoryMessage)
	visible = EventBus.in_partita
	EventBus.game_mode_changed.connect(onGameModeChange)

func showFeedback(text: String, is_errore: bool) -> void:
	messaggio.text = text
	
	if is_errore:
		bannerStyle.bg_color = COLORE_SFONDO_ERRORE
		bannerStyle.border_color = COLORE_BORDO_ERRORE
		messaggio.modulate = Color(1.0, 0.88, 0.86)
	else:
		bannerStyle.bg_color = COLORE_SFONDO_OK
		bannerStyle.border_color = COLORE_BORDO_OK
		messaggio.modulate = Color(0.88, 1.0, 0.90)
	
	var durata: float = 2.5
	if is_errore:
		durata = 3.5
	
	if _fade_tween != null:
		_fade_tween.kill()
	
	banner.visible = true
	_fade_tween = create_tween()
	_fade_tween.tween_property(banner, "modulate:a", 1.0, 0.15)
	_fade_tween.tween_interval(durata)
	_fade_tween.tween_property(banner, "modulate:a", 0.0, 0.4)
	_fade_tween.tween_callback(banner.hide)

func showDamage(impiantoID: String, nodoID: String, descrizione: String) -> void:
	messaggio.text = descrizione
	
	bannerStyle.bg_color = COLORE_SFONDO_OK
	bannerStyle.border_color = COLORE_BORDO_OK
	messaggio.modulate = Color(0.88, 1.0, 0.90)
	
	var durata: float = 3.5
	
	if _fade_tween != null:
		_fade_tween.kill()
	
	banner.visible = true
	_fade_tween = create_tween()
	_fade_tween.tween_property(banner, "modulate:a", 1.0, 0.15)
	_fade_tween.tween_interval(durata)
	_fade_tween.tween_property(banner, "modulate:a", 0.0, 0.4)
	_fade_tween.tween_callback(banner.hide)

func showInventoryMessage(itemName: String) -> void:
	showFeedback("Inventario pieno! Impossibile raccogliere: " + itemName, true)

func onGameModeChange(inGame: bool) -> void:
	visible = inGame
