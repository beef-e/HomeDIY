extends Node

const MAX_SLOTS = 5 # Da abbassare eventualmente in fase di rilascio

var inventory: Array[Item] = []
var index: int = 0

func aggiungiItem(item: Item) -> bool:
	if(inventory.size() >= MAX_SLOTS):
		print("Inventario pieno, impossibile raccogliere")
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
	for i in range(inventory):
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
