class_name Item
extends RefCounted

enum Categoria {ATTREZZO, NUOVO, USATO}
var id: String
var nome: String
var icona: Texture2D
var tipo: Categoria
var infinito: bool

func _init(p_id: String, p_nome: String, p_tipo: Categoria, p_inf: bool = false ,p_icona: Texture2D = null) -> void:
	id = p_id
	nome = p_nome
	tipo = p_tipo
	infinito = p_inf
	icona = p_icona
