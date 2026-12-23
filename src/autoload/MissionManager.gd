extends Node

var missioniAttive: Dictionary = {}
var missioniCompletate: Array[Dictionary] = []

func _ready() -> void:
	EventBus.guasto_scoperto.connect(guastoScoperto)
	EventBus.riparazione_completata.connect(riparazioneCompletata)

func guastoScoperto(impiantoID: String, nodoID: String, descrizione: String) -> void:
	if missioniAttive.has(nodoID):
		return
	
	missioniAttive[nodoID] = {
		"impiantoID": impiantoID,
		"nodoID": nodoID,
		"descrizione": descrizione
	}
	
	EventBus.mission_update.emit(missioniAttive.size())

func riparazioneCompletata(impiantoID: String, nodoID: String) -> void:
	if (missioniAttive.has(nodoID) == false):
		return
	
	var completed: Dictionary = missioniAttive[nodoID]
	missioniAttive.erase(nodoID)
	completed["impiantoID"] = impiantoID
	missioniCompletate.push_front(completed) 
	EventBus.mission_update.emit(missioniAttive.size())

func get_numero_attive() -> int:
	return missioniAttive.size()

func get_lista_attive() -> Array:
	return missioniAttive.values()
