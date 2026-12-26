class_name NodoImpianto
extends RefCounted

enum TipoNodo {SORGENTE, CONTROLLO, TERMINALE}
var id: String
var nome: String
var trigger: bool # true se aperto
var tipo: TipoNodo
var pesoGuasto: float 
var scoperto: bool

func _init(p_id: String, p_nome: String, p_tipo: TipoNodo) -> void:
	id = p_id
	nome = p_nome
	trigger = true
	tipo = p_tipo
	scoperto = false
	if (tipo == TipoNodo.SORGENTE):
		pesoGuasto = 0.0
	

func is_on() -> bool:
	return trigger

func reset() -> void:
	pass

func attiva(nodoAttuale: NodoImpianto, idPadre: String) -> void:
	pass

func is_working() -> bool:
	return false

func toggle() -> void:
	trigger = not trigger
