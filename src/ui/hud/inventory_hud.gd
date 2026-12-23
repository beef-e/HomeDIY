extends CanvasLayer
var tweenFade: Tween

@onready var slot_container: HBoxContainer = $HBox_slots
@onready var slot_panels: Array[PanelContainer] = [
	$HBox_slots/PanelContainer,
	$HBox_slots/PanelContainer2,
	$HBox_slots/PanelContainer3,
	$HBox_slots/PanelContainer4,
	$HBox_slots/PanelContainer5,
]
@onready var slot_labels: Array[Label] = [
	$HBox_slots/PanelContainer/Label,
	$HBox_slots/PanelContainer2/Label,
	$HBox_slots/PanelContainer3/Label,
	$HBox_slots/PanelContainer4/Label,
	$HBox_slots/PanelContainer5/Label
]

func _ready() -> void:
	slot_container.modulate.a = 0.0
	slot_container.visible = false
	EventBus.inventory_updated.connect(aggiornaHUDInventario)
	visible = EventBus.in_partita
	EventBus.game_mode_changed.connect(onGameModeChange)

func aggiornaHUDInventario(slots: Array[Item], index: int) -> void:
	for i: int in range(slot_labels.size()):
		if i < slots.size():
			# Scrive il nome dell'Item presente in quello slot
			slot_labels[i].text = slots[i].nome

			# Evidenzia lo slot attualmente selezionato
			if i == index:
				slot_panels[i].self_modulate = Color(1.0, 0.85, 0.35)
				slot_labels[i].set("theme_override_colors/font_color", Color(1.0, 0.85, 0.35))
			else:
				slot_panels[i].self_modulate = Color(1.0, 1.0, 1.0, 0.75)
				slot_labels[i].set("theme_override_colors/font_color", Color(1.0, 1.0, 1.0))

		else:
			# Slot vuoto
			slot_labels[i].text = ""
			slot_panels[i].self_modulate = Color(0.7, 0.7, 0.7, 0.5)
	_mostra_temporaneamente()

func _mostra_temporaneamente() -> void:
	if tweenFade != null:
		tweenFade.kill()
	
	slot_container.visible = true
	tweenFade = create_tween()
	# Appare in 0.2 secondi
	tweenFade.tween_property(slot_container, "modulate:a", 1.0, 0.2)
	# Resta visibile per 3 secondi
	tweenFade.tween_interval(3.0)
	# Sparisce in 0.5 secondi
	tweenFade.tween_property(slot_container, "modulate:a", 0.0, 0.5)
	tweenFade.tween_callback(slot_container.hide)

func onGameModeChange(inGame: bool) -> void:
	visible = inGame

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_E:
			#if (slot_container.visible):
				#print("prova")
				#tweenFade.pause()
				#tweenFade.tween_property(slot_container, "modulate:a", 0.0, 0.5)
				#tweenFade.tween_callback(slot_container.hide)
			#else:
				_mostra_temporaneamente()
