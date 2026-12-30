extends Node2D
@onready var sfondo_light: Sprite2D = $sfondo_light
@onready var sfondo_dark: Sprite2D = $sfondo_dark

func _ready() -> void:
	if(ImpiantiManager.elettrico.ricercaNodo("MAGN_LUCI").is_working() == false):
		sfondo_dark.visible = true
		sfondo_light.visible = false

func _on_interruttore_luce_pressed() -> void:
	sfondo_light.visible = not sfondo_light.visible
	sfondo_dark.visible = not sfondo_dark.visible
	EventBus.interactable_clicked.emit("interruttore_camera")
