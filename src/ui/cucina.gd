extends Node2D

@onready var sfondo_dark: Sprite2D = $Sfondo_dark
@onready var sfondo_light: Sprite2D = $Sfondo_light
@onready var burners_overlay: Sprite2D = $Burners_overlay
@onready var faucet_overlay: Sprite2D = $Faucet_overlay
@onready var oven_overlay: Sprite2D = $Oven_overlay

# TODO: aggiungere controlli per propagazione di tensione/pressione
func _on_interruttore_luce_pressed() -> void:
	sfondo_dark.visible=!sfondo_dark.visible
	sfondo_light.visible=!sfondo_light.visible
	EventBus.interactable_clicked.emit("interruttore_cucina")

func _on_interruttore_burners_pressed() -> void:
	burners_overlay.visible=!burners_overlay.visible
	EventBus.interactable_clicked.emit("interruttore_fornelli")


func _on_interruttore_faucet_pressed() -> void:
	faucet_overlay.visible=not faucet_overlay.visible
	EventBus.interactable_clicked.emit("interruttore_lavabo_cucina")


func _on_interruttore_oven_pressed() -> void:
	oven_overlay.visible = not oven_overlay.visible
	EventBus.interactable_clicked.emit("interruttore_forno")
