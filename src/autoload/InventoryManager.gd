extends Node

const MAX_SLOTS = 5 # Da abbassare eventualmente in fase di rilascio

var inventory: Array[Item] = []
var index: int = 0
var contenitori: Dictionary = {}

func _ready() -> void:
	inizializzaContenitori()

func aggiungiItem(item: Item) -> bool:
	if(inventory.size() >= MAX_SLOTS):
		print("Inventario pieno, impossibile raccogliere")
		EventBus.inventory_full.emit(item.nome)
		return false
	inventory.append(item)
	index = inventory.size() - 1
	EventBus.inventory_updated.emit(inventory, 0)
	return true

func consumaItem() -> Item:
	if inventory.is_empty():
		return null

	var rimosso = inventory[index]
	rimuoviItem(rimosso.id)
	return rimosso

func rimuoviItem(itemID: String) -> bool:
	for i in range(MAX_SLOTS):
		if (inventory[i].id == itemID):
			inventory.remove_at(i)
			index = clampi(index, 0, max(0, inventory.size() - 1))
			EventBus.inventory_updated.emit(inventory, index)
			return true
	return false

func getSelectedItem() -> Item:
	if inventory.is_empty():
		return null
	return inventory[index]

func selezionaSlot(nuovo_index: int) -> void:
	if nuovo_index >= 0 and nuovo_index < inventory.size():
		index = nuovo_index
		EventBus.inventory_updated.emit(inventory, index)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_1:
			selezionaSlot(0)
		elif event.keycode == KEY_2:
			selezionaSlot(1)
		elif event.keycode == KEY_3:
			selezionaSlot(2)
		elif event.keycode == KEY_4:
			selezionaSlot(3)
		elif event.keycode == KEY_5:
			selezionaSlot(4)

func inizializzaContenitori() -> void:
	inventory.clear()
	contenitori["cassettiera"] = [
		Item.new("NASTRO_ISOLANTE", "Nastro Isolante", Item.Categoria.ATTREZZO),
		Item.new("LAMPADINA_SPECCHIO_NUOVA", "Lampadina LED per specchio", Item.Categoria.NUOVO, true),
		Item.new("FORBICI", "Un paio di forbici", Item.Categoria.ATTREZZO),
		Item.new("GUARNIZIONI", "Guarnizioni per tubi", Item.Categoria.NUOVO, true),
		Item.new("FUSIBILE", "Fusibile 16A", Item.Categoria.NUOVO, true),
		Item.new("Nastro Americano", "Nastro americano", Item.Categoria.ATTREZZO),
		Item.new("VITI_PICCOLE", "Viti piccole piatte", Item.Categoria.NUOVO, true),
		Item.new("VITI_LUNGHE", "Viti lunghe a croce", Item.Categoria.NUOVO, true),
		Item.new("STURALAVANDINI", "Sturalavandini", Item.Categoria.ATTREZZO)
	]
	contenitori["cassetta_attrezzi"] = [
		Item.new("CACCIAVITE_CROCE", "Cacciavite Isolato a croce", Item.Categoria.ATTREZZO),
		Item.new("CACCIAVITE_PIATTO", "Cacciavite Isolato piatto", Item.Categoria.ATTREZZO),
		Item.new("CERCAFASE", "Cacciavite Cercafase", Item.Categoria.ATTREZZO),
		Item.new("MARTELLO", "Martello", Item.Categoria.ATTREZZO),
		Item.new("TRAPANO", "Trapano", Item.Categoria.ATTREZZO),
		Item.new("CHIAVE_INGLESE", "Chiave inglese", Item.Categoria.ATTREZZO),
		Item.new("MULTIMETRO", "Tester multimetro", Item.Categoria.ATTREZZO),
	]

func getOggettiContenitore(contenitoreID: String) -> Array:
	return contenitori.get(contenitoreID)
