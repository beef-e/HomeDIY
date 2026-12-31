extends Node

const SAVE_PATH: String = "user://savegame.json"

var game_data: Dictionary = {
	"settings": {
		"master_volume": 1.0,
		"colorblind_mode": false
	},
	"progress": {
		#"unlocked_rooms": ["cucina", "sgabuzzino"],
		#"completed_missions": []
	}
}

func _ready() -> void:
	load_game()

func ha_salvataggio() -> bool:
	return game_data.has("progress") and game_data["progress"] is Dictionary and not game_data["progress"].is_empty()

func save_game() -> bool:
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Errore apertura file di salvataggio: " + str(FileAccess.get_open_error()))
		return false
	
	var json_string: String = JSON.stringify(game_data, "\t")
	file.store_string(json_string)
	file.close()
	return true

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return

	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return
	
	var content: String = file.get_as_text()
	file.close()
	
	var parsed: Variant = JSON.parse_string(content)
	if parsed is Dictionary:
		if parsed.has("settings") and parsed["settings"] is Dictionary:
			game_data["settings"].merge(parsed["settings"], true)
		if parsed.has("progress") and parsed["progress"] is Dictionary:
			game_data["progress"] = parsed["progress"]
	else:
		push_warning("File savegame.json corrotto, ripristino valori di default.")


func salva_partita() -> bool:
	game_data["progress"] = {
		"elettrico": _serializza_elettrico(),
		"idraulico": _serializza_idraulico(),
		"inventario": _serializza_inventario(),
		"contenitori": _serializza_contenitori(),
		"missioni": _serializza_missioni(),
	}
	return save_game()

func carica_partita() -> bool:
	if not ha_salvataggio():
		return false
	
	var p: Dictionary = game_data["progress"]
	if p.has("elettrico") and p["elettrico"] is Dictionary:
		_applica_elettrico(p["elettrico"])
	if p.has("idraulico") and p["idraulico"] is Dictionary:
		_applica_idraulico(p["idraulico"])
	if p.has("inventario"):
		_applica_inventario(p["inventario"])
	if p.has("contenitori"):
		_applica_contenitori(p["contenitori"])
	if p.has("missioni"):
		_applica_missioni(p["missioni"])
	
	ImpiantiManager.aggiorna_stato_elettrico() 
	ImpiantiManager.aggiorna_stato_idraulico()
	return true


func nuova_partita() -> void:
	game_data["progress"] = {}
	save_game() # Azzera il progresso su disco ma conserva "settings"
	ImpiantiManager._ready()
	InventoryManager.inizializzaContenitori()
	MissionManager.missioniAttive.clear()
	MissionManager.missioniCompletate.clear()
	GuastiManager.timer.start(randf_range(GuastiManager.min_tempo_guasti, GuastiManager.max_tempo_guasti))


func _serializza_idraulico() -> Dictionary:
	var out: Dictionary = {}
	var ids: Array[String] = ImpiantiManager.idraulico.get_tutti_gli_id()
	for id: String in ids:
		if out.has(id):
			continue
		var nodo := ImpiantiManager.idraulico.ricercaNodo(id) as NodoIdraulico
		if nodo == null:
			continue
		var entry: Dictionary = {
			"trigger": nodo.trigger,
			"scoperto": nodo.scoperto,
			"guarnizione": int(nodo.statoGuarnizione),
		}
		if nodo.tipo == NodoImpianto.TipoNodo.SORGENTE:
			entry["pressione"] = int(nodo.statoPressione)
		out[id] = entry
	return out


func _applica_idraulico(dati: Dictionary) -> void:
	for id: String in dati.keys():
		var nodo := ImpiantiManager.idraulico.ricercaNodo(id) as NodoIdraulico
		if nodo == null or not (dati[id] is Dictionary):
			continue
		var e: Dictionary = dati[id]
		nodo.trigger = bool(e.get("trigger", nodo.trigger))
		nodo.scoperto = bool(e.get("scoperto", false))
		nodo.statoGuarnizione = int(e.get("guarnizione", 0)) as NodoIdraulico.Guarnizione
		if nodo.tipo == NodoImpianto.TipoNodo.SORGENTE and e.has("pressione"):
			nodo.statoPressione = int(e["pressione"]) as NodoIdraulico.Pressione


func _serializza_elettrico() -> Dictionary:
	var out: Dictionary = {}
	var ids: Array[String] = ImpiantiManager.elettrico.get_tutti_gli_id()
	for id: String in ids:
		if out.has(id):
			continue
		var nodo := ImpiantiManager.elettrico.ricercaNodo(id) as NodoElettrico
		if nodo == null:
			continue
		out[id] = {
			"trigger": nodo.trigger,
			"scoperto": nodo.scoperto,
			"condizione": nodo.condizione
		}
	return out

func _applica_elettrico(dati: Dictionary) -> void:
	for id: String in dati.keys():
		var nodo := ImpiantiManager.elettrico.ricercaNodo(id) as NodoElettrico
		if nodo == null or not (dati[id] is Dictionary):
			continue
		var e: Dictionary = dati[id]
		nodo.trigger = bool(e.get("trigger", nodo.trigger))
		nodo.scoperto = bool(e.get("scoperto", false))
		nodo.condizione = int(e.get("condizione", NodoElettrico.Status.SANO)) as NodoElettrico.Status


func _item_to_dict(item: Item) -> Dictionary:
	return {
		"id": item.id,
		"nome": item.nome,
		"categoria": int(item.tipo),
		"infinito": bool(item.infinito),
	}

func _dict_to_item(d: Dictionary) -> Item:
	var item_id: String = str(d.get("id", ""))
	var nome: String = str(d.get("nome", ""))
	var categoria: Item.Categoria = int(d.get("categoria", 0)) as Item.Categoria
	var infinito: bool = bool(d.get("infinito", false))
	return Item.new(item_id, nome, categoria, infinito)


func _serializza_inventario() -> Dictionary:
	var items_salvati: Array = []
	for item: Item in InventoryManager.inventory:
		if item != null:
			items_salvati.append(_item_to_dict(item))
	return {
		"index": InventoryManager.index,
		"items": items_salvati,
	}

func _applica_inventario(dati: Variant) -> void:
	if not (dati is Dictionary):
		return
	var d: Dictionary = dati
	var raw_items: Variant = d.get("items", [])
	if not (raw_items is Array):
		return
	
	var nuovi_items: Array[Item] = []
	for entry in raw_items:
		if entry is Dictionary:
			nuovi_items.append(_dict_to_item(entry))
	
	InventoryManager.inventory.assign(nuovi_items)
	var nuovo_index: int = int(d.get("index", 0))
	if InventoryManager.inventory.is_empty():
		InventoryManager.index = 0
	else:
		InventoryManager.index = clampi(nuovo_index, 0, InventoryManager.inventory.size() - 1)
	
	EventBus.inventory_updated.emit(InventoryManager.inventory, InventoryManager.index)


func _serializza_contenitori() -> Dictionary:
	var out: Dictionary = {}
	for id_contenitore in InventoryManager.contenitori.keys():
		var raw_lista: Variant = InventoryManager.contenitori[id_contenitore]
		if not (raw_lista is Array):
			continue
		var lista_salvata: Array = []
		for item in raw_lista:
			if item is Item:
				lista_salvata.append(_item_to_dict(item))
		out[str(id_contenitore)] = lista_salvata
	return out

func _applica_contenitori(dati: Variant) -> void:
	if not (dati is Dictionary):
		return
	var d: Dictionary = dati
	for id_raw in d.keys():
		var id_contenitore: String = str(id_raw)
		var raw_lista: Variant = d[id_raw]
		if not (raw_lista is Array):
			continue
		var lista: Array = []
		for entry in raw_lista:
			if entry is Dictionary:
				lista.append(_dict_to_item(entry))
		InventoryManager.contenitori[id_contenitore] = lista


func _serializza_missioni() -> Dictionary:
	var attive: Array = []
	for m in MissionManager.missioniAttive.values():
		attive.append({
			"impiantoID": str(m.impiantoID),
			"nodoID": str(m.nodoID),
			"descrizione": str(m.descrizione),
		})

	var completate: Array = []
	for m in MissionManager.missioniCompletate:
		completate.append({
			"impiantoID": str(m.impiantoID),
			"nodoID": str(m.nodoID),
			"descrizione": str(m.descrizione),
		})
	
	return {
		"attive": attive,
		"completate": completate,
	}

func _applica_missioni(dati: Variant) -> void:
	if not (dati is Dictionary):
		return
	var d: Dictionary = dati
	
	MissionManager.missioniAttive.clear()
	MissionManager.missioniCompletate.clear()
	
	var raw_attive: Variant = d.get("attive", [])
	if raw_attive is Array:
		for entry in raw_attive:
			if not (entry is Dictionary):
				continue
			MissionManager.missioniAttive[entry.get("nodoID")] = entry
	
	var raw_completate: Variant = d.get("completate", [])
	if raw_completate is Array:
		for entry in raw_completate:
			if not (entry is Dictionary):
				continue
			MissionManager.missioniCompletate.append({
				"impiantoID": str(entry.get("impiantoID", "")),
				"nodoID": str(entry.get("nodoID", "")),
				"descrizione": str(entry.get("descrizione", "")),
			})
