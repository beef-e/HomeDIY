extends Node2D

@onready var sfondo_dark: Sprite2D = $Sfondo_dark
@onready var sfondo_light: Sprite2D = $Sfondo_light
@onready var burners_overlay: Sprite2D = $Burners_overlay


func _on_interruttore_luce_pressed() -> void:
	sfondo_dark.visible=!sfondo_dark.visible
	sfondo_light.visible=!sfondo_light.visible
	EventBus.interactable_clicked.emit("interruttore_cucina")

func _on_interruttore_burners_pressed() -> void:
	burners_overlay.visible=!burners_overlay.visible
	EventBus.interactable_clicked.emit("interruttore_fornelli")
