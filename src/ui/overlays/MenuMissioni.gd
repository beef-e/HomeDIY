extends BaseOverlay

@onready var missionList: VBoxContainer = $PanelContainer/MainVBox/ScrollContainer/MissionList

func _ready() -> void:
	EventBus.mission_update.connect(missionUpdated)
	updateMissionList()

func missionUpdated(_num_attive: int) -> void:
	updateMissionList()

func updateMissionList() -> void:
	for figlio: Node in missionList.get_children():
		figlio.queue_free()
	
	var attive: Array = MissionManager.get_lista_attive()
	var titoloAttive := Label.new()
	titoloAttive.text = "Guasti attivi: (" + str(attive.size()) + ")"
	missionList.add_child(titoloAttive)
	
	if attive.is_empty():
		var vuota := Label.new()
		vuota.text = "Nessun guasto rilevato al momento"
		vuota.modulate = Color(0.8, 0.8, 0.8)
		missionList.add_child(vuota)
	else:
		for missione: Dictionary in attive:
			var riga := Label.new()
			riga.text = "- [" + missione["impiantoID"] + "] " + missione["descrizione"]
			riga.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			missionList.add_child(riga)
	
	if (MissionManager.missioniCompletate.is_empty() == false):
		var separatore := HSeparator.new()
		missionList.add_child(separatore)
		
		var titoloRisolte := Label.new()
		titoloRisolte.text = "Riparazioni completate"
		missionList.add_child(titoloRisolte)
		
		for missione: Dictionary in MissionManager.missioniCompletate:
			var riga := Label.new()
			riga.text = "[] [%s] %s" % [missione["impiantoID"], missione["descrizione"]]
			riga.modulate = Color(0.55, 0.9, 0.55)
			riga.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			missionList.add_child(riga)

func _on_button_chiudi_pressed() -> void:
	chiudi()
