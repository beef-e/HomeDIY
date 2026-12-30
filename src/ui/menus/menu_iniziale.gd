extends Control
## Menù iniziale di HomeDIY.



@export_file("*.tscn") var scenaGioco: String = ""

@export var fileSalvataggio: String = "user://savegame.json"


const PAUSA := preload("res://src/ui/menus/menu_pausa.tscn")

@onready var btnNuova: Button = $Menu/NuovaPartita
@onready var btnRiprendi: Button = $Menu/RiprendiPartita


func _ready() -> void:
	get_tree().paused = false
	btnRiprendi.disabled = not SaveManager.ha_salvataggio()


func _avviaGioco() -> void:
	SaveManager.nuova_partita()
	get_tree().paused = false
	get_tree().change_scene_to_file(scenaGioco)


func _attivaPausa() -> void:
	var radice := get_tree().root
	if radice.has_node("MenuPausa"):
		return
	radice.add_child(PAUSA.instantiate())


func _onNuovaPartitaPressed() -> void:
	_avviaGioco()


func _onRiprendiPartitaPressed() -> void:
	if not SaveManager.carica_partita():
		btnRiprendi.disabled = true
		return
	_avviaGioco()


func _onImpostazioniPressed() -> void:
	print("Impostazioni: da fare")


func _onCreditiPressed() -> void:
	print("Crediti: da fare")


func _onEsciPressed() -> void:
	get_tree().quit()
