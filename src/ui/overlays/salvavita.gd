extends BaseOverlay

@onready var interruttore_1: Sprite2D = $PanelContainer/interruttore_1
@onready var interruttore_2: Sprite2D = $PanelContainer/interruttore_2
@onready var interruttore_3: Sprite2D = $PanelContainer/interruttore_3


func _on_button_chiudi_pressed() -> void:
	chiudi()

func _on_button_interruttore_1_pressed() -> void:
	pass

func _on_button_interruttore_2_pressed() -> void:
	pass # Replace with function body.

func _on_button_interruttore_3_pressed() -> void:
	pass # Replace with function body.
