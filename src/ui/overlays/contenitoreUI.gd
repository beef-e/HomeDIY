extends BaseOverlay

@onready var titolo_contenitore: Label = $Pannelli/PannelloContenitore/VBoxContainer/TitoloContenitore
@onready var lista_contenitore: VBoxContainer = $Pannelli/PannelloContenitore/VBoxContainer/ListaContenitore
@onready var titolo_inventario: Label = $Pannelli/PannelloInventario/VBoxContainer/TitoloInventario
@onready var lista_inventario: VBoxContainer = $Pannelli/PannelloInventario/VBoxContainer/ListaInventario

var contenitoreID: String = ""

func _ready() -> void:
	InventoryHud.setBlock(true)

func inizializza(dati: Dictionary) -> void:
	contenitoreID = dati.get("contenitore_id", "")
	titolo_contenitore.text = dati.get("titolo", "Contenitore")
	listUpdate()

func listUpdate() -> void:
	# 1. Svuota i bottoni precedenti da entrambe le colonne
	for figlio: Node in lista_contenitore.get_children():
		figlio.queue_free()
	for figlio: Node in lista_inventario.get_children():
		figlio.queue_free()
	
	# 2. Popola la colonna di sinistra (Contenitore)
	var oggetti_contenitore: Array = InventoryManager.getOggettiContenitore(contenitoreID)
	for i: int in range(oggetti_contenitore.size()):
		var item := oggetti_contenitore[i] as Item
		var btn := Button.new()
		btn.text = item.nome
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.pressed.connect(moveToInventario.bind(i))
		lista_contenitore.add_child(btn)
	
	# 3. Popola la colonna di destra (Inventario Giocatore)
	var oggetti_player: Array[Item] = InventoryManager.inventory
	titolo_inventario.text = "Il tuo Inventario (%d/%d)" % [oggetti_player.size(), InventoryManager.MAX_SLOTS]
	
	for i: int in range(oggetti_player.size()):
		var item: Item = oggetti_player[i]
		var btn := Button.new()
		btn.text = item.nome
		btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		btn.pressed.connect(_on_sposta_in_contenitore.bind(i))
		lista_inventario.add_child(btn)

func moveToInventario(indice_contenitore: int) -> void:
	var oggetti_contenitore: Array = InventoryManager.getOggettiContenitore(contenitoreID)
	if indice_contenitore < 0 or indice_contenitore >= oggetti_contenitore.size():
		return
	
	var item := oggetti_contenitore[indice_contenitore] as Item
	if InventoryManager.aggiungiItem(item):
		if(item.infinito == false): 
			oggetti_contenitore.remove_at(indice_contenitore)
		listUpdate()

func _on_sposta_in_contenitore(indice_inventario: int) -> void:
	InventoryManager.selezionaSlot(indice_inventario)
	var item: Item = InventoryManager.getSelectedItem()
	InventoryManager.rimuoviItem(item.id)
	if item != null:
		var oggetti_contenitore: Array = InventoryManager.getOggettiContenitore(contenitoreID)
		oggetti_contenitore.append(item)
		listUpdate()

func _on_button_chiudi_pressed() -> void:
	match contenitoreID:
		"cassetta_attrezzi":
			EventBus.play_sfx.emit("cassetta_chiudi")
		"cassettiera":
			EventBus.play_sfx.emit("cassettiera_chiudi")
	InventoryHud.setBlock(false)
	chiudi()
