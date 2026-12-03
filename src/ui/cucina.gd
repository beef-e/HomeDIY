extends Node2D

@onready var sfondo_dark: Sprite2D = $Sfondo_dark
@onready var sfondo_light: Sprite2D = $Sfondo_light


func _on_interruttore_luce_pressed() -> void:
	sfondo_dark.visible=!sfondo_dark.visible
	sfondo_light.visible=!sfondo_light.visible
	EventBus.interactable_clicked.emit("interruttore_cucina")
