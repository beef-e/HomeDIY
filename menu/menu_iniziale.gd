extends Control
## Menù iniziale di HomeDIY.
## Per farlo funzionare, seleziona il nodo "MenuIniziale" e, nell'Ispettore,
## scegli nel campo "Scena Gioco" la scena con cui parte il gioco (la cucina).

# Scena che si apre con "Nuova partita" (si sceglie dall'Ispettore, senza toccare il codice).
@export_file("*.tscn") var scena_gioco: String = ""
# Dove il gioco salverà la partita (da cambiare quando il salvataggio sarà pronto).
@export var file_salvataggio: String = "user://salvataggio.save"

# Schermata di pausa (Esc), che resta attiva mentre si gioca.
const PAUSA := preload("res://menu/menu_pausa.tscn")

@onready var btn_nuova: Button = $Menu/NuovaPartita
@onready var btn_riprendi: Button = $Menu/RiprendiPartita


func _ready() -> void:
	# "Riprendi partita" resta grigio finché non esiste un salvataggio.
	btn_riprendi.disabled = not FileAccess.file_exists(file_salvataggio)
	btn_nuova.grab_focus()


func _avvia_gioco() -> void:
	if scena_gioco == "":
		push_warning("MenuIniziale: manca la scena del gioco. Selezionala nell'Ispettore (campo 'Scena Gioco').")
		return
	_attiva_pausa()
	get_tree().change_scene_to_file(scena_gioco)


# Aggiunge la schermata di pausa (una sola volta): resta attiva anche cambiando stanza.
func _attiva_pausa() -> void:
	var radice := get_tree().root
	if radice.has_node("MenuPausa"):
		return
	radice.add_child(PAUSA.instantiate())


func _on_nuova_partita_pressed() -> void:
	_avvia_gioco()


func _on_riprendi_partita_pressed() -> void:
	# DA FARE (quando il salvataggio esiste): caricare i dati, poi avviare il gioco.
	_avvia_gioco()


func _on_impostazioni_pressed() -> void:
	print("Impostazioni: da fare")


func _on_crediti_pressed() -> void:
	print("Crediti: da fare")


func _on_esci_pressed() -> void:
	get_tree().quit()
