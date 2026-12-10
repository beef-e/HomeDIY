class_name Item
extends RefCounted

enum Categoria {ATTREZZO, NUOVO, USATO}
var id: String
var nome: String
var icona: Texture2D
var tipo: Categoria

func _init(p_id: String, p_nome: String, p_tipo: Categoria, p_icona: Texture2D = null) -> void:
	id = p_id
	nome = p_nome
	tipo = p_tipo
	icona = p_icona
