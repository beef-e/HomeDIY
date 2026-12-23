class_name GrafoCasa
extends RefCounted

const SCENE_STANZE: Dictionary = {
	"cucina": "res://src/ui/rooms/cucina.tscn",
	"bagno": "res://src/ui/rooms/bagno.tscn",
	"camera": "res://src/ui/rooms/camera.tscn",
	"sgabuzzino": "res://src/ui/rooms/sgabuzzino.tscn"
}

# Nomi leggibili per eventuali etichette a schermo
const NOMI_STANZE: Dictionary = {
	"cucina": "Cucina",
	"bagno": "Bagno",
	"camera": "Camera da Letto",
	"sgabuzzino": "Sgabuzzino"
}

const COLLEGAMENTI: Dictionary = {
	"cucina": ["sgabuzzino", "bagno"],
	"bagno": ["cucina", "camera"],
	"camera": ["bagno", "sgabuzzino"],
	"sgabuzzino": ["camera", "cucina",]
}

static func get_destinazioni(stanza_id: String) -> Array:
	return COLLEGAMENTI.get(stanza_id, [])

static func get_percorso_scena(stanza_id: String) -> String:
	return SCENE_STANZE.get(stanza_id, "")
