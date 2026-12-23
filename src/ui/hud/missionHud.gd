extends CanvasLayer

const MISSION_MENU_SCENE: PackedScene = preload("res://src/ui/overlays/MenuMissioni.tscn")
const MANUAL_SCENE: PackedScene = preload("res://src/ui/overlays/Manuale.tscn")

@onready var missionbtn: Button = $Schermo/HBoxContainer/Missionbtn
@onready var manualebtn: Button = $Schermo/HBoxContainer/Manualebtn

var aperto_da_hud: bool = false

func _ready() -> void:
	EventBus.mission_update.connect(MissionButtonUpdate)
	MissionButtonUpdate(MissionManager.get_numero_attive())
	visible = EventBus.in_partita
	EventBus.game_mode_changed.connect(onGameModeChange)

func MissionButtonUpdate(num_attive: int) -> void:
	missionbtn.text = "Missioni: " + str(num_attive)
	if num_attive > 0:
		missionbtn.modulate = Color(1.0, 0.8, 0.4)
	else:
		missionbtn.modulate = Color.WHITE

func menuToggle() -> void:
	if aperto_da_hud and OverlayManager.isOpen():
		OverlayManager.chiudiCorrente()
		aperto_da_hud = false
	else:
		OverlayManager.apriOverlay(MISSION_MENU_SCENE)
		aperto_da_hud = true

func manualToggle() -> void:
	if aperto_da_hud and OverlayManager.isOpen():
		OverlayManager.chiudiCorrente()
		aperto_da_hud = false
	else:
		OverlayManager.apriOverlay(MANUAL_SCENE)
		aperto_da_hud = true

func onGameModeChange(inGame: bool) -> void:
	visible = inGame

func _unhandled_input(event: InputEvent) -> void:
	if not EventBus.in_partita or get_tree().paused:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_J:
			menuToggle()
		elif event.keycode == KEY_M:
			manualToggle()

func _on_missionbtn_pressed() -> void:
	menuToggle()

func _on_manualebtn_pressed() -> void:
	manualToggle()
