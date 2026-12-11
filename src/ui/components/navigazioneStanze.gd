extends CanvasLayer

@export_enum("cucina", "bagno", "camera", "sgabuzzino") var stanza_corrente: String = "cucina"
@onready var button_left: Button = $Control/ButtonLeft
@onready var button_right: Button = $Control/ButtonRight
@onready var label_destinazione: Label = $Control/LabelDestinazione


var destinazioni: Array = []

func _ready() -> void:
	if label_destinazione != null:
		label_destinazione.visible = false
	
	destinazioni = GrafoCasa.get_destinazioni(stanza_corrente)
	
	button_left.visible = true
	button_left.pressed.connect(bottoneNavigazionePressed.bind(destinazioni[0]))
	button_left.mouse_entered.connect(hoverEntrata.bind(destinazioni[0]))
	button_left.mouse_exited.connect(hoverUscita)
	
	button_right.visible = true
	button_right.pressed.connect(bottoneNavigazionePressed.bind(destinazioni[1]))
	button_right.mouse_entered.connect(hoverEntrata.bind(destinazioni[1]))
	button_right.mouse_exited.connect(hoverUscita)

func bottoneNavigazionePressed(idDestinazione: String) -> void: 
	var percorso: String = GrafoCasa.get_percorso_scena(idDestinazione)
	# call_deferred evita conflitti se il cambio scena avviene durante un evento UI
	get_tree().call_deferred("change_scene_to_file", percorso)

func hoverEntrata(idDestinazione: String) -> void:
	if label_destinazione != null:
		label_destinazione.text = GrafoCasa.NOMI_STANZE.get(idDestinazione, idDestinazione)
		label_destinazione.visible = true

func hoverUscita() -> void:
	if label_destinazione != null:
		label_destinazione.visible = false

	
	
	
	
	
	
